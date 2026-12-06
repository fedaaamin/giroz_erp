import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/sales/logic/cubit/returns_cubit.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/eligible_delivery.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/data/models/return/return_create_request.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_actions_row.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_sheet_handle.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/add_return/add_return_fields.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/add_return/add_return_items_step.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/add_return/add_return_title.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_result.dart';
import 'package:giroz_erp/features/sales/data/models/return/returnable_delivery_item.dart';
import 'package:giroz_erp/features/sales/data/models/return/create_sales_return_item.dart';

Future<bool?> showAddReturnSheet(BuildContext context) {
  final cubit = context.read<ReturnsCubit>();
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const AddReturnSheet()),
  );
}

class AddReturnSheet extends StatefulWidget {
  const AddReturnSheet({super.key});

  @override
  State<AddReturnSheet> createState() => _AddReturnSheetState();
}

class _AddReturnSheetState extends State<AddReturnSheet> {
  static const int _pageSize = 20;

  final _notesController = TextEditingController();
  final _quantityControllers = <String, TextEditingController>{};
  final _noteControllers = <String, TextEditingController>{};

  DateTime _requestDate = DateTime.now();
  List<QuotationLookupOption> _customers = const [];
  int _customersPage = 1;
  bool _customersHasNext = false;
  List<QuotationLookupOption> _deliveryOptions = const [];
  final Map<String, EligibleDelivery> _deliveryById = {};
  int _deliveriesPage = 1;
  bool _deliveriesHasNext = false;
  String _deliveryMenuKey = 'all';
  List<ReturnableDeliveryItem> _items = const [];
  String? _customerId;
  String _customerName = '';
  EligibleDelivery? _delivery;
  bool _loadingDeliveries = true;
  bool _loadingItems = false;
  bool _saving = false;
  String? _error;
  bool _lastQuantityRejected = false;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
    _loadDeliveries();
  }

  @override
  void dispose() {
    _notesController.dispose();
    _disposeItemControllers();
    super.dispose();
  }

  Future<void> _loadCustomers() async {
    try {
      final page = await _loadCustomerPage(1);
      if (!mounted) return;
      setState(() {
        _customers = page.items;
        _customersPage = page.pageNumber;
        _customersHasNext = page.hasNextPage;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _message(error));
    }
  }

  Future<QuotationLookupPage> _loadCustomerPage(int page) {
    return context.read<ReturnsCubit>().loadReturnCustomers(
      pageNumber: page,
      pageSize: _pageSize,
    );
  }

  Future<void> _loadDeliveries() async {
    setState(() {
      _loadingDeliveries = true;
      _error = null;
    });
    try {
      final page = await _loadDeliveryPage(1);
      if (!mounted) return;
      setState(() {
        _deliveryOptions = page.items;
        _deliveriesPage = page.pageNumber;
        _deliveriesHasNext = page.hasNextPage;
        _loadingDeliveries = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _message(error);
        _loadingDeliveries = false;
      });
    }
  }

  Future<QuotationLookupPage> _loadDeliveryPage(int page) async {
    final result = await context.read<ReturnsCubit>().loadEligibleDeliveries(
      customer: _filterCustomerId,
      pageNumber: page,
      pageSize: _pageSize,
    );
    for (final item in result.items) {
      _deliveryById[item.deliveryId] = item;
    }
    return QuotationLookupPage(
      items: [
        for (final item in result.items)
          QuotationLookupOption(id: item.deliveryId, name: item.deliveryNumber),
      ],
      pageNumber: result.pageNumber,
      pageSize: _pageSize,
      totalCount: result.items.length,
      totalPages: result.hasNextPage
          ? result.pageNumber + 1
          : result.pageNumber,
      hasPreviousPage: result.pageNumber > 1,
      hasNextPage: result.hasNextPage,
    );
  }

  String? get _filterCustomerId {
    final id = _customerId;
    if (id == null || id.startsWith('name:')) return null;
    return id;
  }

  Future<void> _onCustomer(QuotationLookupDropdownResult result) async {
    final id = result.selected.id;
    if (id == _customerId) return;
    final selected = _delivery;
    final keepDelivery = selected != null && selected.customerId == id;
    if (!keepDelivery) _disposeItemControllers();
    setState(() {
      _customerId = id;
      _customerName = result.selected.name;
      _deliveryMenuKey = id;
      _deliveryOptions = const [];
      _deliveriesPage = 1;
      _deliveriesHasNext = false;
      if (!keepDelivery) {
        _delivery = null;
        _items = const [];
      }
    });
    await _loadDeliveries();
  }

  Future<void> _onDelivery(QuotationLookupDropdownResult result) async {
    final delivery = _deliveryById[result.selected.id];
    if (delivery == null || delivery.deliveryId == _delivery?.deliveryId) {
      return;
    }
    setState(() {
      _delivery = delivery;
      _customerId = _customerIdFor(delivery);
      _customerName = _customerLabel(delivery);
    });
    await _loadItems(delivery);
  }

  String? _customerIdFor(EligibleDelivery delivery) {
    if (delivery.customerId.isNotEmpty) return delivery.customerId;
    if (delivery.customerName.isEmpty) return null;
    return 'name:${delivery.customerName}';
  }

  String _customerLabel(EligibleDelivery delivery) {
    for (final customer in _customers) {
      if (customer.id == delivery.customerId && customer.name.isNotEmpty) {
        return customer.name;
      }
    }
    return delivery.customerName;
  }

  List<QuotationLookupOption> get _customerOptions {
    final id = _customerId;
    if (id == null || _customers.any((customer) => customer.id == id)) {
      return _customers;
    }
    return [QuotationLookupOption(id: id, name: _customerName), ..._customers];
  }

  void _onCustomersPage(QuotationLookupDropdownResult result) {
    setState(() {
      _customers = result.items;
      _customersPage = result.pageNumber;
      _customersHasNext = result.hasNextPage;
    });
  }

  void _onDeliveriesPage(QuotationLookupDropdownResult result) {
    setState(() {
      _deliveryOptions = result.items;
      _deliveriesPage = result.pageNumber;
      _deliveriesHasNext = result.hasNextPage;
    });
  }

  Future<void> _loadItems(EligibleDelivery delivery) async {
    setState(() {
      _loadingItems = true;
      _error = null;
      _items = const [];
    });
    try {
      final rows = await context.read<ReturnsCubit>().loadReturnableItems(
        delivery.deliveryId,
      );
      if (!mounted) return;
      _bindItemControllers(rows);
      setState(() {
        _items = rows;
        _loadingItems = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _message(error);
        _loadingItems = false;
      });
    }
  }

  void _bindItemControllers(List<ReturnableDeliveryItem> rows) {
    _disposeItemControllers();
    for (final item in rows) {
      _quantityControllers[item.deliveryItemId] = TextEditingController();
      _noteControllers[item.deliveryItemId] = TextEditingController();
    }
  }

  void _disposeItemControllers() {
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    for (final controller in _noteControllers.values) {
      controller.dispose();
    }
    _quantityControllers.clear();
    _noteControllers.clear();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _requestDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() => _requestDate = picked);
  }

  Future<void> _save() async {
    if (_saving) return;
    final request = _request();
    if (request == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<ReturnsCubit>().add(request);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      _show(_message(error));
    }
  }

  CreateSalesReturnRequest? _request() {
    final l10n = AppLocalizations.of(context);
    final delivery = _delivery;
    if (delivery == null) {
      _show(l10n.chooseDeliveryOrder);
      return null;
    }
    final items = _selectedItems(l10n);
    if (items == null) return null;
    final notes = _notesController.text.trim();
    return CreateSalesReturnRequest(
      deliveryId: delivery.deliveryId,
      requestDate: _requestDate,
      notes: notes.isEmpty ? null : notes,
      items: items,
    );
  }

  List<CreateSalesReturnItem>? _selectedItems(AppLocalizations l10n) {
    final items = <CreateSalesReturnItem>[];
    for (final item in _items) {
      final selected = _selectedItem(item, l10n);
      if (selected == null && _lastQuantityRejected) return null;
      if (selected != null) items.add(selected);
    }
    if (items.isEmpty) {
      _show(l10n.returnItemRequired);
      return null;
    }
    return items;
  }

  CreateSalesReturnItem? _selectedItem(
    ReturnableDeliveryItem item,
    AppLocalizations l10n,
  ) {
    _lastQuantityRejected = false;
    final text = _quantityControllers[item.deliveryItemId]?.text.trim() ?? '';
    if (text.isEmpty) return null;
    final quantity = double.tryParse(text);
    if (quantity == null || quantity > item.maxReturnableQuantity) {
      _lastQuantityRejected = true;
      _show(l10n.quantityTooHigh);
      return null;
    }
    if (quantity <= 0) return null;
    final note = _noteControllers[item.deliveryItemId]?.text.trim() ?? '';
    return CreateSalesReturnItem(
      deliveryItemId: item.deliveryItemId,
      itemId: item.itemId,
      quantity: quantity,
      unitPrice: item.unitPrice,
      issueNote: note.isEmpty ? null : note,
    );
  }

  void _show(String message) {
    setState(() => _error = message);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _message(Object error) {
    if (error is ApiException && error.message.isNotEmpty) return error.message;
    return AppLocalizations.of(context).errorGeneric;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : const Color(0xFFF9F9FF);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 560,
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: Material(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                  children: [
                    const SalesSheetHandle(),
                    const SizedBox(height: 14),
                    AddReturnTitle(
                      title: l10n.addNewReturn,
                      onClose: _saving ? () {} : () => Navigator.pop(context),
                      closeIcon: Icons.close_rounded,
                    ),
                    const SizedBox(height: 12),
                    if (_loadingDeliveries) const LinearProgressIndicator(),
                    if (_error != null)
                      Text(_error!, style: TextStyle(color: scheme.error)),
                    AddReturnFields(
                      returnDate: _requestDate,
                      onPickDate: _pickDate,
                      customers: _customerOptions,
                      customersPage: _customersPage,
                      customersHasNext: _customersHasNext,
                      loadCustomersPage: _loadCustomerPage,
                      onCustomersPage: _onCustomersPage,
                      customerId: _customerId,
                      customerName: _customerName,
                      onCustomer: _onCustomer,
                      deliveries: _deliveryOptions,
                      deliveriesPage: _deliveriesPage,
                      deliveriesHasNext: _deliveriesHasNext,
                      loadDeliveriesPage: _loadDeliveryPage,
                      onDeliveriesPage: _onDeliveriesPage,
                      deliveryId: _delivery?.deliveryId,
                      deliveryNumber: _delivery?.deliveryNumber ?? '',
                      onDelivery: _onDelivery,
                      notesController: _notesController,
                      deliveryMenuKey: _deliveryMenuKey,
                    ),
                    const SizedBox(height: 16),
                    AddReturnItemsStep(
                      items: _items,
                      quantityControllers: _quantityControllers,
                      noteControllers: _noteControllers,
                      loading: _loadingItems,
                      error: null,
                    ),
                    const SizedBox(height: 24),
                    SalesActionsRow(
                      primaryLabel: l10n.saveReturn,
                      secondaryLabel: l10n.discard,
                      onPrimary: _saving ? () {} : _save,
                      onSecondary: _saving
                          ? () {}
                          : () => Navigator.pop(context),
                    ),
                  ],
                ),
                if (_saving)
                  const Positioned.fill(
                    child: Stack(
                      children: [
                        ModalBarrier(
                          dismissible: false,
                          color: Color(0x66000000),
                        ),
                        Center(child: CircularProgressIndicator()),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
