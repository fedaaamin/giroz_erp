import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/sales/data/models/create_customer/created_customer.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_form_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_quotation_option.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_quotations_page.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/logic/catalog_line_ids.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_actions_row.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_sheet_handle.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/add_quotation_items_section.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/add_quotation_notes_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_dialog.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/add_sales_order_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_result.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';

Future<SalesOrder?> showAddSalesOrderSheet(
  BuildContext context, {
  SalesOrder? initial,
}) {
  return showModalBottomSheet<SalesOrder>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => AddSalesOrderSheet(initial: initial),
  );
}

class AddSalesOrderSheet extends StatefulWidget {
  const AddSalesOrderSheet({super.key, this.initial});

  final SalesOrder? initial;

  @override
  State<AddSalesOrderSheet> createState() => _AddSalesOrderSheetState();
}

class _AddSalesOrderSheetState extends State<AddSalesOrderSheet> {
  String? _customerId;
  String? _status = 'Draft';
  String? _currencyId;
  String? _paymentTermId;
  String? _pendingPaymentTermId;
  String? _pendingPaymentTermName;
  String? _salesId;
  bool _salesPersonChosen = false;
  DateTime _orderDate = DateTime.now();
  DateTime? _expectedDelivery;
  late final TextEditingController _quotationCtrl;
  late final TextEditingController _notesCtrl;
  late final List<SalesOrderLineItem> _lineItems;
  double _shippingFee = 250;
  bool _loadingLookups = true;
  bool _refreshingLookups = false;
  bool _saving = false;
  QuotationFormLookups? _lookups;
  List<QuotationLookupOption> _customers = const [];
  int _customersPageNumber = 1;
  bool _customersHasNextPage = false;
  List<QuotationLookupOption> _salesUsers = const [];
  int _salesUsersPageNumber = 1;
  bool _salesUsersHasNextPage = false;
  List<QuotationCatalogItem> _catalogItems = const [];
  int _itemsPageNumber = 1;
  bool _itemsHasNextPage = false;
  String? _quotationId;
  List<QuotationLookupOption> _quotations = const [];
  int _quotationsPageNumber = 1;
  bool _quotationsHasNextPage = false;
  final Map<String, SalesOrderQuotationOption> _quotationById = {};

  bool get _isEdit => widget.initial != null;

  bool get _quotationRequired =>
      !_isEdit &&
      context.read<CompanyConfigCubit>().state.modules.quotationRequiredInSalesOrder;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _customerId = initial?.customerId;
    _currencyId = initial?.currencyId;
    _paymentTermId = initial?.paymentTermId;
    _salesId = initial?.salesPersonId;
    _status = initial == null ? 'Draft' : initial.status;
    _orderDate = initial?.orderDate ?? DateTime.now();
    _expectedDelivery = initial?.expectedDelivery;
    _quotationId = initial?.quotationId;
    _quotationCtrl = TextEditingController(
      text: initial?.quotationNumber ?? '',
    );
    _notesCtrl = TextEditingController(text: initial?.notes ?? '');
    _lineItems = List<SalesOrderLineItem>.from(initial?.lineItems ?? const []);
    _shippingFee = initial?.shippingFee ?? 250;
    _loadLookups();
  }

  @override
  void dispose() {
    _quotationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLookups({String? customerId}) async {
    final id = customerId ?? _customerId ?? '';
    final hasForm = _lookups != null;
    setState(() {
      if (hasForm) {
        _refreshingLookups = true;
      } else {
        _loadingLookups = true;
      }
    });
    try {
      final repo = sl<SalesRepository>();
      final needCustomers = _customers.isEmpty;
      final customersFuture = needCustomers
          ? repo.getOrderCustomers()
          : Future<QuotationLookupPage?>.value(null);
      final lookupsFuture = repo.getOrderFormLookups(customerId: id);
      final salesFuture = repo.getOrderSalesPersons(customerId: id);
      final results = await Future.wait<Object?>([
        customersFuture,
        lookupsFuture,
        salesFuture,
      ]);
      if (!mounted) return;
      final customersPage = results[0] as QuotationLookupPage?;
      final lookups = results[1] as QuotationFormLookups;
      final salesPage = results[2] as QuotationLookupPage;
      setState(() {
        if (customersPage != null) {
          _customers = List<QuotationLookupOption>.from(customersPage.items);
          _customersPageNumber = customersPage.pageNumber;
          _customersHasNextPage = customersPage.hasNextPage;
        }
        _lookups = lookups;
        _salesUsers = [
          for (final user in salesPage.items)
            if (user.id.trim().isNotEmpty) user,
        ];
        _salesUsersPageNumber = salesPage.pageNumber;
        _salesUsersHasNextPage = salesPage.hasNextPage;
        _catalogItems = const [];
        _itemsPageNumber = 0;
        _itemsHasNextPage = false;
        _currencyId ??=
            _idMatching(lookups.currencies, widget.initial?.currency) ??
            (lookups.baseCurrencyId.isNotEmpty
                ? lookups.baseCurrencyId
                : (lookups.currencies.isEmpty
                      ? null
                      : lookups.currencies.first.id));
        _paymentTermId ??=
            _idMatching(lookups.paymentTerms, widget.initial?.paymentTerms) ??
            (lookups.paymentTerms.isEmpty
                ? null
                : lookups.paymentTerms.first.id);
        _salesId ??= _idMatching(_salesUsers, widget.initial?.salesRep);
        _applyPendingPaymentTerm();
        _keepCurrentSalesPerson();
        _fillMissingLineIds();
        _loadingLookups = false;
        _refreshingLookups = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingLookups = false;
        _refreshingLookups = false;
      });
    }
  }

  Future<QuotationLookupPage> _loadCustomersPage(int nextPage) {
    return sl<SalesRepository>().getOrderCustomers(pageNumber: nextPage);
  }

  Future<QuotationLookupPage> _loadSalesUsersPage(int nextPage) {
    return sl<SalesRepository>().getOrderSalesPersons(
      customerId: _customerId ?? '',
      pageNumber: nextPage,
    );
  }

  Future<QuotationLookupPage> _loadQuotationsPage(int nextPage) async {
    final page = await _cacheQuotationsPage(nextPage);
    return page.toLookupPage();
  }

  Future<SalesOrderQuotationsPage> _cacheQuotationsPage(int pageNumber) async {
    final page = await sl<SalesRepository>().getOrderQuotations(
      pageNumber: pageNumber,
    );
    for (final item in page.items) {
      _quotationById[item.id] = item;
    }
    return page;
  }

  Future<void> _onQuotationSelected(
    QuotationLookupDropdownResult result,
  ) async {
    final quotationId = result.selected.id.trim();
    setState(() {
      _quotations = result.items;
      _quotationsPageNumber = result.pageNumber;
      _quotationsHasNextPage = result.hasNextPage;
      _quotationId = quotationId;
      _quotationCtrl.text =
          _quotationById[quotationId]?.quotationNumber ?? result.selected.code;
      _refreshingLookups = true;
    });
    if (quotationId.isEmpty) {
      setState(() => _refreshingLookups = false);
      return;
    }
    try {
      // GET /api/sales/quotations/{id}
      final detail = await sl<SalesRepository>().getQuotationById(quotationId);
      if (!mounted) return;
      _applyQuotationDetails(detail);
    } catch (error) {
      if (!mounted) return;
      setState(() => _refreshingLookups = false);
      _showMessage('$error');
    }
  }

  void _applyQuotationDetails(Quotation detail) {
    final customerId = detail.customerId?.trim() ?? '';
    final customerName = detail.customerName.trim();
    final salesId = detail.salesId?.trim() ?? '';
    final paymentTermId = detail.paymentTermId?.trim() ?? '';
    final currencyId = detail.currencyId?.trim() ?? '';
    final paymentTermName = detail.paymentTerm?.trim() ?? '';
    final currencyName = detail.currency.trim();
    setState(() {
      _quotationId = detail.id;
      _quotationCtrl.text = detail.number;
      _notesCtrl.text = detail.notes ?? '';
      _orderDate = detail.createdAt;
      if (detail.expiryDate != null) {
        _expectedDelivery = detail.expiryDate;
      }
      if (customerId.isNotEmpty) {
        _customerId = customerId;
        final customer = QuotationLookupOption(
          id: customerId,
          name: customerName.isEmpty ? customerId : customerName,
        );
        _customers = [
          customer,
          ..._customers.where((item) => item.id != customer.id),
        ];
      }
      if (currencyId.isNotEmpty) {
        _currencyId = currencyId;
        _ensureCurrencyOption(currencyId, currencyName);
      }
      if (paymentTermId.isNotEmpty) {
        _paymentTermId = paymentTermId;
        final lookups = _lookups;
        if (lookups != null) {
          _lookups = lookups.includingPaymentTerm(
            QuotationLookupOption(
              id: paymentTermId,
              name: paymentTermName.isEmpty ? paymentTermId : paymentTermName,
            ),
          );
        }
      }
      if (salesId.isNotEmpty) {
        _salesId = salesId;
        _salesPersonChosen = true;
        final salesName = detail.associatedBy?.trim() ?? salesId;
        _salesUsers = [
          QuotationLookupOption(id: salesId, name: salesName),
          ..._salesUsers.where((item) => item.id != salesId),
        ];
      }
      _lineItems
        ..clear()
        ..addAll(detail.lineItems);
      _refreshingLookups = false;
    });
  }

  void _ensureCurrencyOption(String currencyId, String currencyName) {
    final lookups = _lookups;
    if (lookups == null) return;
    for (final item in lookups.currencies) {
      if (item.id == currencyId) return;
    }
    _lookups = QuotationFormLookups(
      customers: lookups.customers,
      paymentTerms: lookups.paymentTerms,
      salesPersons: lookups.salesPersons,
      currencies: [
        QuotationLookupOption(
          id: currencyId,
          name: currencyName.isEmpty ? currencyId : currencyName,
        ),
        ...lookups.currencies,
      ],
      taxes: lookups.taxes,
      leads: lookups.leads,
      isLeadRequired: lookups.isLeadRequired,
      baseCurrencyId: lookups.baseCurrencyId,
      permissions: lookups.permissions,
      defaultTaxId: lookups.defaultTaxId,
      isTaxLocked: lookups.isTaxLocked,
    );
  }

  Future<void> _openCreateCustomer() async {
    final created = await showCreateCustomerDialog(context);
    if (created == null || !mounted) return;
    _rememberCustomerPaymentTerm(created);
    final option = QuotationLookupOption(id: created.id, name: created.name);
    await _onCustomerSelected(
      QuotationLookupDropdownResult(
        selected: option,
        items: [option, ..._customers.where((item) => item.id != option.id)],
        pageNumber: _customersPageNumber,
        hasNextPage: _customersHasNextPage,
      ),
    );
  }

  void _rememberCustomerPaymentTerm(CreatedCustomer created) {
    final id = created.paymentTermId.trim();
    if (id.isEmpty) return;
    _pendingPaymentTermId = id;
    _pendingPaymentTermName = created.paymentTermName;
    _paymentTermId = id;
  }

  void _applyPendingPaymentTerm() {
    final id = _pendingPaymentTermId?.trim() ?? '';
    final lookups = _lookups;
    if (id.isEmpty || lookups == null) return;
    final name = _pendingPaymentTermName?.trim() ?? '';
    _paymentTermId = id;
    _lookups = lookups.includingPaymentTerm(
      QuotationLookupOption(id: id, name: name.isEmpty ? id : name),
    );
    _pendingPaymentTermId = null;
    _pendingPaymentTermName = null;
  }

  Future<void> _onCustomerSelected(QuotationLookupDropdownResult result) async {
    setState(() {
      _customers = result.items;
      _customersPageNumber = result.pageNumber;
      _customersHasNextPage = result.hasNextPage;
      _customerId = result.selected.id;
    });
    await _loadLookups(customerId: result.selected.id);
  }

  void _keepCurrentSalesPerson() {
    final id = _salesId?.trim() ?? '';
    final name = widget.initial?.salesRep?.trim() ?? '';
    if (id.isEmpty && name.isEmpty) return;
    for (final user in _salesUsers) {
      if (id.isNotEmpty && user.id == id) return;
      if (name.isNotEmpty &&
          user.name.trim().toLowerCase() == name.toLowerCase()) {
        _salesId ??= user.id;
        return;
      }
    }
    if (id.isEmpty) return;
    _salesUsers = [
      QuotationLookupOption(id: id, name: name.isEmpty ? id : name),
      ..._salesUsers,
    ];
  }

  String? _idMatching(List<QuotationLookupOption> options, String? label) {
    final needle = label?.trim().toLowerCase() ?? '';
    if (needle.isEmpty) return null;
    for (final option in options) {
      if (option.id.toLowerCase() == needle) return option.id;
      if (option.code.toLowerCase() == needle) return option.id;
      if (option.name.toLowerCase() == needle) return option.id;
    }
    return null;
  }

  String? _optionName(List<QuotationLookupOption> options, String? id) {
    if (id == null) return null;
    for (final option in options) {
      if (option.id == id) return option.name;
    }
    return null;
  }

  Future<void> _addOrEditItem({int? index}) async {
    final customerId = _customerId?.trim() ?? '';
    if (customerId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).selectCustomer)),
      );
      return;
    }
    final lookups = _lookups;
    final currencyName =
        _optionName(lookups?.currencies ?? const [], _currencyId) ?? 'EGP';
    final result = await showAddQuotationLineItemSheet(
      context: context,
      initial: index == null ? null : _lineItems[index],
      currencyLabel: currencyName,
      customerId: customerId,
      catalogItems: _catalogItems,
      taxes: lookups?.taxes ?? const [],
      pageNumber: _itemsPageNumber,
      hasNextPage: _itemsHasNextPage,
      defaultTaxId: lookups?.defaultTaxId ?? '',
      isTaxLocked: lookups?.isTaxLocked ?? false,
      loadItems: sl<SalesRepository>().getOrderItems,
    );
    if (result == null || !mounted) return;
    setState(() {
      if (index == null) {
        _lineItems.add(result);
      } else {
        _lineItems[index] = result;
      }
    });
  }

  Future<void> _pickDate({required bool expected}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: expected
          ? (_expectedDelivery ?? _orderDate.add(const Duration(days: 7)))
          : _orderDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (expected) {
        _expectedDelivery = picked;
      } else {
        _orderDate = picked;
      }
    });
  }

  Future<void> _create() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    if (_quotationRequired && (_quotationId?.trim().isEmpty ?? true)) {
      _showMessage(l10n.quotationRequired);
      return;
    }
    if (_customerId == null || _customerId!.trim().isEmpty) {
      _showMessage(l10n.selectCustomer);
      return;
    }
    if (!_isEdit && _lineItems.isEmpty) {
      _showMessage(l10n.addItem);
      return;
    }
    _fillMissingLineIds();
    final draft = _draftOrder();
    if (_isEdit) {
      Navigator.pop(context, draft);
      return;
    }
    setState(() => _saving = true);
    try {
      final saved = await sl<SalesRepository>().createOrder(draft);
      if (!mounted) return;
      Navigator.pop(context, saved);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage('$error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _fillMissingLineIds() {
    final lookups = _lookups;
    final filled = fillCatalogLineIds(
      items: _lineItems,
      catalogItems: _catalogItems,
      taxes: lookups?.taxes ?? const [],
      quotationRules: false,
      defaultTaxId: lookups?.defaultTaxId ?? '',
      isTaxLocked: lookups?.isTaxLocked ?? false,
    );
    _lineItems
      ..clear()
      ..addAll(filled);
  }

  SalesOrder _draftOrder() {
    final lookups = _lookups;
    final initial = widget.initial;
    final id = initial?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final number = initial?.number ?? 'SO-${id.substring(id.length - 4)}';
    final itemsSubtotal = _lineItems.fold<double>(0, (sum, e) => sum + e.total);
    final taxAmount = _lineItems.fold<double>(0, (sum, e) => sum + e.taxAmount);
    final deduction = _lineItems.fold<double>(
      0,
      (sum, e) => sum + e.displayDeductionTax,
    );
    final grandTotal = itemsSubtotal + taxAmount + _shippingFee - deduction;
    final customerName =
        _optionName(_customers, _customerId) ?? initial?.customerName ?? '';
    return SalesOrder(
      id: id,
      number: number,
      customerName: customerName,
      customerId: _customerId,
      amount: grandTotal,
      status: _isEdit ? (widget.initial?.status ?? 'Draft') : 'Draft',
      orderDate: _orderDate,
      quotationNumber: _quotationCtrl.text.trim().isEmpty
          ? null
          : _quotationCtrl.text.trim(),
      quotationId: _quotationId?.trim().isEmpty ?? true
          ? null
          : _quotationId!.trim(),
      currency:
          _optionName(lookups?.currencies ?? const [], _currencyId) ??
          initial?.currency ??
          'EGP',
      currencyId: _currencyId,
      salesRep: _salesPersonChosen
          ? (_optionName(_salesUsers, _salesId) ?? initial?.salesRep)
          : initial?.salesRep,
      salesPersonId: _salesPersonChosen ? _salesId : null,
      paymentTerms:
          _optionName(lookups?.paymentTerms ?? const [], _paymentTermId) ??
          initial?.paymentTerms,
      paymentTermId: _paymentTermId,
      expectedDelivery: _expectedDelivery,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      lineItems: List.unmodifiable(_lineItems),
      shippingFee: _shippingFee,
      primaryContact: initial?.primaryContact,
      billingAddress: initial?.billingAddress,
      shippingAddress: initial?.shippingAddress,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : const Color(0xFFF9F9FF);
    final currencyLabel =
        _optionName(_lookups?.currencies ?? const [], _currencyId) ?? 'EGP';
    final title = _isEdit ? l10n.editOrder : l10n.addNewSalesOrder;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 640,
            maxHeight: MediaQuery.sizeOf(context).height * 0.88,
          ),
          child: Material(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: _loadingLookups && _lookups == null
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                      children: [
                        const SalesSheetHandle(),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? scheme.onSurface
                                      : AppColors.onSurface,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                        if (_refreshingLookups) ...[
                          const SizedBox(height: 8),
                          const LinearProgressIndicator(),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 12),
                        AddSalesOrderFields(
                          customerId: _customerId,
                          customers: _customers,
                          customersPageNumber: _customersPageNumber,
                          customersHasNextPage: _customersHasNextPage,
                          loadCustomersPage: _loadCustomersPage,
                          onCustomerSelected: _onCustomerSelected,
                          onCreateCustomer: _openCreateCustomer,
                          onCustomersPageLoaded: (result) => setState(() {
                            _customers = result.items;
                            _customersPageNumber = result.pageNumber;
                            _customersHasNextPage = result.hasNextPage;
                          }),
                          currencyId: _currencyId,
                          currencies: _lookups?.currencies ?? const [],
                          onCurrency: (value) =>
                              setState(() => _currencyId = value),
                          paymentTermId: _paymentTermId,
                          paymentTerms: _lookups?.paymentTerms ?? const [],
                          onPaymentTerm: (value) =>
                              setState(() => _paymentTermId = value),
                          salesId: _salesId,
                          salesLabel:
                              _optionName(_salesUsers, _salesId) ??
                              widget.initial?.salesRep,
                          salesUsers: _salesUsers,
                          salesUsersPageNumber: _salesUsersPageNumber,
                          salesUsersHasNextPage: _salesUsersHasNextPage,
                          loadSalesUsersPage: _loadSalesUsersPage,
                          onSalesUserSelected: (result) => setState(() {
                            _salesUsers = result.items;
                            _salesUsersPageNumber = result.pageNumber;
                            _salesUsersHasNextPage = result.hasNextPage;
                            _salesId = result.selected.id;
                            _salesPersonChosen = true;
                          }),
                          onSalesUsersPageLoaded: (result) => setState(() {
                            _salesUsers = result.items;
                            _salesUsersPageNumber = result.pageNumber;
                            _salesUsersHasNextPage = result.hasNextPage;
                          }),
                          status: _isEdit ? _status : 'Draft',
                          orderDate: _orderDate,
                          expectedDelivery: _expectedDelivery,
                          quotationCtrl: _quotationCtrl,
                          quotationRequired: _quotationRequired,
                          quotationId: _quotationId,
                          quotations: _quotations,
                          quotationsPageNumber: _quotationsPageNumber,
                          quotationsHasNextPage: _quotationsHasNextPage,
                          loadQuotationsPage: _quotationRequired
                              ? _loadQuotationsPage
                              : null,
                          onQuotationSelected: _quotationRequired
                              ? _onQuotationSelected
                              : null,
                          onQuotationsPageLoaded: (result) => setState(() {
                            _quotations = result.items;
                            _quotationsPageNumber = result.pageNumber;
                            _quotationsHasNextPage = result.hasNextPage;
                          }),
                          onPickOrderDate: () => _pickDate(expected: false),
                          onPickExpected: () => _pickDate(expected: true),
                        ),
                        const SizedBox(height: 20),
                        Divider(
                          color: scheme.outlineVariant.withValues(alpha: 0.35),
                        ),
                        const SizedBox(height: 12),
                        AddQuotationItemsSection(
                          items: _lineItems,
                          currency: currencyLabel,
                          onAdd: () => _addOrEditItem(),
                          onEdit: (index) => _addOrEditItem(index: index),
                          onDelete: (index) =>
                              setState(() => _lineItems.removeAt(index)),
                        ),
                        const SizedBox(height: 14),
                        AddQuotationNotesField(controller: _notesCtrl),
                        const SizedBox(height: 20),
                        SalesActionsRow(
                          primaryLabel: _saving ? l10n.loading : l10n.save,
                          secondaryLabel: l10n.discard,
                          onPrimary: _saving ? () {} : _create,
                          onSecondary: () => Navigator.pop(context),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
