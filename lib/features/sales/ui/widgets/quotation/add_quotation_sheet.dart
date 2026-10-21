import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/created_customer.dart';
import 'package:giroz_erp/features/sales/data/models/quotation.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_create_request.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_form_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lead_prefill.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_update_request.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_actions_row.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_sheet_handle.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_dialog.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation_fields.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation_items_section.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation_line_item_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation_notes_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_lookup_dropdown.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<Quotation?> showAddQuotationSheet(
  BuildContext context, {
  QuotationLeadPrefill? leadPrefill,
  Quotation? initial,
}) {
  return showModalBottomSheet<Quotation>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) =>
        AddQuotationSheet(leadPrefill: leadPrefill, initial: initial),
  );
}

class AddQuotationSheet extends StatefulWidget {
  const AddQuotationSheet({super.key, this.leadPrefill, this.initial});

  final QuotationLeadPrefill? leadPrefill;
  final Quotation? initial;

  @override
  State<AddQuotationSheet> createState() => _AddQuotationSheetState();
}

class _AddQuotationSheetState extends State<AddQuotationSheet> {
  DateTime _startDate = DateTime.now();
  DateTime _expiryDate = DateTime.now().add(const Duration(days: 14));
  String? _currencyId;
  String? _customerId;
  String? _leadId;
  String? _salesId;
  String? _paymentTermId;
  String? _pendingPaymentTermId;
  String? _pendingPaymentTermName;

  final _notesCtrl = TextEditingController();
  final List<SalesOrderLineItem> _items = [];
  final List<QuotationCatalogItem> _catalogItems = [];
  final List<String> _deletedLineItemIds = [];
  List<QuotationLookupOption> _customers = const [];
  int _customersPageNumber = 0;
  bool _customersHasNextPage = false;

  QuotationFormLookups? _lookups;
  List<QuotationLookupOption> _salesUsers = const [];
  int _salesUsersPageNumber = 0;
  bool _salesUsersHasNextPage = false;
  bool _loadingLookups = true;
  bool _saving = false;
  String? _loadError;
  int _itemsPageNumber = 0;
  bool _hasNextItemsPage = false;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    _applyInitialOrPrefill();
    final customerId = _customerId?.trim() ?? '';
    if (customerId.isEmpty) {
      _bootstrapCustomers();
    } else {
      _loadForCustomer(customerId);
    }
  }

  void _applyInitialOrPrefill() {
    final initial = widget.initial;
    if (initial != null) {
      _customerId = initial.customerId?.trim().isEmpty == true
          ? null
          : initial.customerId;
      _leadId = initial.leadId?.trim().isEmpty == true ? null : initial.leadId;
      final salesId = initial.salesId?.trim() ?? '';
      final associatedBy = initial.associatedBy?.trim() ?? '';
      _salesId = salesId.isNotEmpty
          ? salesId
          : (associatedBy.isEmpty ? null : associatedBy);
      _currencyId = initial.currencyId;
      _paymentTermId = initial.paymentTermId;
      _startDate = initial.createdAt;
      _expiryDate =
          initial.expiryDate ?? initial.createdAt.add(const Duration(days: 14));
      _notesCtrl.text = initial.notes ?? '';
      _items.addAll(initial.lineItems);
      return;
    }

    final prefill = widget.leadPrefill;
    if (prefill == null) return;
    _customerId = prefill.customerId.trim().isEmpty ? null : prefill.customerId;
    _leadId = prefill.leadId.trim().isEmpty ? null : prefill.leadId;
    _salesId = prefill.assignedUserId.trim().isEmpty
        ? null
        : prefill.assignedUserId.trim();
  }

  /// Map current selection to lookup id. Empty if user picked nothing.
  /// Never auto-picks a default user (e.g. admin).
  String? _resolveSalesId(List<QuotationLookupOption> options) {
    final current = _salesId?.trim() ?? '';
    if (current.isEmpty || options.isEmpty) return null;

    for (final option in options) {
      if (option.id == current) return option.id;
    }
    final currentLower = current.toLowerCase();
    for (final option in options) {
      if (option.name.trim().toLowerCase() == currentLower) return option.id;
    }
    // Display name without matching lookup id → do not send as SalesId.
    return null;
  }

  /// Value for API `SalesId` — null/empty when none chosen.
  String _salesIdForRequest() => _resolveSalesId(_salesUsers) ?? '';

  Future<void> _bootstrapCustomers() async {
    setState(() {
      _loadingLookups = true;
      _loadError = null;
    });
    try {
      final repo = sl<SalesRepository>();
      final customersPage = await repo.getQuotationCustomers();
      final lookups = await repo.getQuotationFormLookups(customerId: '');
      final salesPage = await repo.getQuotationSalesPersons(customerId: '');
      if (!mounted) return;
      setState(() {
        _applyCustomersPage(customersPage, replace: true);
        _lookups = lookups;
        _applySalesUsersPage(salesPage, replace: true);
        _catalogItems.clear();
        _itemsPageNumber = 0;
        _hasNextItemsPage = false;
        _loadingLookups = false;
        _applyDefaults(lookups);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingLookups = false;
        _loadError = AppLocalizations.of(context).errorGeneric;
      });
    }
  }

  Future<void> _loadForCustomer(String customerId) async {
    setState(() {
      _loadingLookups = true;
      _loadError = null;
    });
    try {
      final repo = sl<SalesRepository>();
      final customersFuture = _customers.isEmpty
          ? repo.getQuotationCustomers()
          : Future<QuotationLookupPage?>.value(null);
      final lookupsFuture = repo.getQuotationFormLookups(
        customerId: customerId,
      );
      final salesFuture = repo.getQuotationSalesPersons(customerId: customerId);
      final itemsFuture = repo.getQuotationItems(
        customerId: customerId,
        pageNumber: 1,
        pageSize: _isEdit ? 100 : 20,
      );
      final customersPage = await customersFuture;
      final lookups = await lookupsFuture;
      final salesPage = await salesFuture;
      final page = await itemsFuture;
      if (!mounted) return;
      setState(() {
        if (customersPage != null) {
          _applyCustomersPage(customersPage, replace: true);
        }
        _lookups = lookups;
        _applySalesUsersPage(salesPage, replace: true);
        _catalogItems
          ..clear()
          ..addAll(page.items);
        _itemsPageNumber = page.pageNumber;
        _hasNextItemsPage = page.hasNextPage;
        _loadingLookups = false;
        _applyDefaults(lookups);
        _applyPendingPaymentTerm();
        _fillMissingItemIdsFromCatalog();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingLookups = false;
        _loadError = AppLocalizations.of(context).errorGeneric;
      });
    }
  }

  void _applyCustomersPage(QuotationLookupPage page, {required bool replace}) {
    if (replace) {
      _customers = List<QuotationLookupOption>.from(page.items);
    } else {
      final existingIds = {for (final item in _customers) item.id};
      for (final item in page.items) {
        if (existingIds.add(item.id)) _customers.add(item);
      }
    }
    _customersPageNumber = page.pageNumber;
    _customersHasNextPage = page.hasNextPage;
  }

  void _applySalesUsersPage(QuotationLookupPage page, {required bool replace}) {
    if (replace) {
      _salesUsers = [
        for (final user in page.items)
          if (user.id.trim().isNotEmpty) user,
      ];
    } else {
      final existingIds = {for (final item in _salesUsers) item.id};
      for (final item in page.items) {
        if (item.id.trim().isEmpty) continue;
        if (existingIds.add(item.id)) _salesUsers.add(item);
      }
    }
    _salesUsersPageNumber = page.pageNumber;
    _salesUsersHasNextPage = page.hasNextPage;
  }

  Future<QuotationLookupPage> _loadCustomersPage(int nextPage) {
    return sl<SalesRepository>().getQuotationCustomers(pageNumber: nextPage);
  }

  Future<QuotationLookupPage> _loadSalesUsersPage(int nextPage) {
    return sl<SalesRepository>().getQuotationSalesPersons(
      customerId: _customerId?.trim() ?? '',
      pageNumber: nextPage,
    );
  }

  /// Detail GET often omits UnitMeasureId / TaxId; fill from catalog.
  void _fillMissingItemIdsFromCatalog() {
    if (_items.isEmpty || _catalogItems.isEmpty) return;
    for (var index = 0; index < _items.length; index++) {
      final item = _items[index];
      if (item.itemId.trim().isEmpty) continue;
      final needsUnit = item.unitMeasureId.trim().isEmpty;
      final needsTax = item.taxId.trim().isEmpty;
      if (!needsUnit && !needsTax) continue;
      QuotationCatalogItem? catalog;
      for (final row in _catalogItems) {
        if (row.itemId == item.itemId) {
          catalog = row;
          break;
        }
      }
      if (catalog == null) continue;
      final unitId = needsUnit
          ? _resolveUnitMeasureId(item, catalog)
          : item.unitMeasureId;
      _items[index] = item.copyWith(
        unitMeasureId: unitId,
        taxId: _taxIdToKeep(item, catalog),
      );
    }
  }

  /// Saved line keeps its tax. Catalog tax is only a fallback for a new line.
  String _taxIdToKeep(SalesOrderLineItem item, QuotationCatalogItem catalog) {
    final saved = item.taxId.trim();
    if (saved.isNotEmpty) return saved;
    if (item.id.trim().isNotEmpty) return _taxIdForSavedRates(item);
    if (catalog.taxId.trim().isNotEmpty) return catalog.taxId;
    return item.taxId;
  }

  String _taxIdForSavedRates(SalesOrderLineItem item) {
    if (item.taxPercentage == 0 && item.deductionPercentage == 0) {
      return item.taxId;
    }
    final taxes = _lookups?.taxes ?? const <QuotationLookupOption>[];
    for (final tax in taxes) {
      if (tax.id.trim().isEmpty) continue;
      final sameRate = (tax.percentage - item.taxPercentage).abs() < 0.001;
      final sameDeduction =
          (tax.deductionPercentage - item.deductionPercentage).abs() < 0.001;
      if (sameRate && sameDeduction) return tax.id;
    }
    return item.taxId;
  }

  String _resolveUnitMeasureId(
    SalesOrderLineItem item,
    QuotationCatalogItem catalog,
  ) {
    final unitName = item.unit.trim().toLowerCase();
    if (unitName.isNotEmpty) {
      for (final uom in catalog.itemUoms) {
        if (uom.name.trim().toLowerCase() == unitName) return uom.id;
      }
      if (catalog.unitMeasureName.trim().toLowerCase() == unitName) {
        return catalog.unitMeasureId;
      }
    }
    if (catalog.unitMeasureId.trim().isNotEmpty) return catalog.unitMeasureId;
    if (catalog.itemUoms.isNotEmpty) return catalog.itemUoms.first.id;
    return '';
  }

  void _applyDefaults(QuotationFormLookups lookups) {
    if (_salesUsers.isEmpty) {
      _salesUsers = [
        for (final user in lookups.salesPersons)
          if (user.id.trim().isNotEmpty) user,
      ];
      _salesUsersPageNumber = 1;
      _salesUsersHasNextPage = false;
    }
    _ensureAssociatedUserInOptions();
    final current = _salesId?.trim() ?? '';
    if (current.isNotEmpty) {
      final resolved = _resolveSalesId(_salesUsers);
      // Keep selection only when it maps to a real user id.
      _salesId = resolved;
    }
    _currencyId ??= lookups.baseCurrencyId.isNotEmpty
        ? lookups.baseCurrencyId
        : (lookups.currencies.isEmpty ? null : lookups.currencies.first.id);
    if (_paymentTermId == null || _paymentTermId!.trim().isEmpty) {
      _paymentTermId = lookups.paymentTerms.isEmpty
          ? null
          : lookups.paymentTerms.first.id;
    }
    _syncLeadWithLookups(lookups);
  }

  bool _mustChooseLead(QuotationFormLookups lookups) {
    return lookups.isLeadRequired ||
        sl<CompanyConfigCubit>().state.modules.leadRequiredInQuotation;
  }

  void _syncLeadWithLookups(QuotationFormLookups lookups) {
    if (!_mustChooseLead(lookups)) {
      if (widget.leadPrefill == null) _leadId = null;
      return;
    }
    if (widget.leadPrefill != null) return;
    final current = _leadId?.trim() ?? '';
    if (current.isEmpty) return;
    final stillThere = lookups.leads.any((lead) => lead.id == current);
    if (!stillThere) _leadId = null;
  }

  /// Keep current associated user visible in dropdown even if missing from API.
  void _ensureAssociatedUserInOptions() {
    final initial = widget.initial;
    if (initial == null) return;
    final salesId = initial.salesId?.trim() ?? '';
    final name = initial.associatedBy?.trim() ?? '';
    if (salesId.isEmpty && name.isEmpty) return;

    for (final user in _salesUsers) {
      if (salesId.isNotEmpty && user.id == salesId) return;
      if (name.isNotEmpty &&
          user.name.trim().toLowerCase() == name.toLowerCase()) {
        return;
      }
    }

    _salesUsers = [
      QuotationLookupOption(
        id: salesId.isNotEmpty ? salesId : name,
        name: name.isNotEmpty ? name : salesId,
      ),
      ..._salesUsers,
    ];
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
      if (!_isEdit) {
        _items.clear();
        _deletedLineItemIds.clear();
      }
      _catalogItems.clear();
      _lookups = null;
      _hasNextItemsPage = false;
      _itemsPageNumber = 0;
    });
    await _loadForCustomer(result.selected.id);
  }

  void _onSalesUserSelected(QuotationLookupDropdownResult result) {
    setState(() {
      _salesUsers = result.items;
      _salesUsersPageNumber = result.pageNumber;
      _salesUsersHasNextPage = result.hasNextPage;
      _salesId = result.selected.id;
    });
  }

  void _onCustomersPageLoaded(QuotationLookupDropdownResult result) {
    setState(() {
      _customers = result.items;
      _customersPageNumber = result.pageNumber;
      _customersHasNextPage = result.hasNextPage;
    });
  }

  void _onSalesUsersPageLoaded(QuotationLookupDropdownResult result) {
    setState(() {
      _salesUsers = result.items;
      _salesUsersPageNumber = result.pageNumber;
      _salesUsersHasNextPage = result.hasNextPage;
    });
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool start}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: start ? _startDate : _expiryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _startDate = picked;
      } else {
        _expiryDate = picked;
      }
    });
  }

  void _showChooseCustomerFirstMessage() {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.chooseCustomerBeforeAddItem),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        ),
      );
  }

  Future<void> _editItem({int? index}) async {
    final customerId = _customerId?.trim() ?? '';
    if (customerId.isEmpty) {
      _showChooseCustomerFirstMessage();
      return;
    }
    final lookups = _lookups;
    if (lookups == null) return;
    final currencyName =
        lookups.optionById(lookups.currencies, _currencyId ?? '')?.name ??
        'EGP';
    final item = await showAddQuotationLineItemSheet(
      context: context,
      catalogItems: _catalogItems,
      taxes: lookups.taxes,
      customerId: customerId,
      pageNumber: _itemsPageNumber,
      hasNextPage: _hasNextItemsPage,
      currencyLabel: currencyName,
      initial: index == null ? null : _items[index],
    );
    if (item == null || !mounted) return;
    setState(() {
      if (index == null) {
        _items.add(item);
      } else {
        _items[index] = item;
      }
    });
  }

  void _deleteItem(int index) {
    final removed = _items[index];
    setState(() {
      _items.removeAt(index);
      if (removed.id.trim().isNotEmpty) {
        _deletedLineItemIds.add(removed.id);
      }
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final lookups = _lookups;
    if (lookups == null || _saving) return;

    final customerId = _customerId?.trim() ?? '';
    if (customerId.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.selectCustomerHint)));
      return;
    }
    if (_mustChooseLead(lookups) && (_leadId?.trim().isEmpty ?? true)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.selectLead)));
      return;
    }
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.addItem)));
      return;
    }

    _fillMissingItemIdsFromCatalog();
    for (final item in _items) {
      if (item.unitMeasureId.trim().isEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
        return;
      }
    }

    final customerName =
        _customerOptionName(customerId) ??
        widget.leadPrefill?.customerName ??
        widget.initial?.customerName ??
        '';

    setState(() => _saving = true);
    try {
      final repo = sl<SalesRepository>();
      final Quotation saved;
      final initial = widget.initial;
      if (initial != null) {
        saved = await repo.updateQuotation(
          QuotationUpdateRequest(
            quotation: initial,
            customerId: customerId,
            currencyId: _currencyId ?? lookups.baseCurrencyId,
            dateStart: _startDate,
            dateExpired: _expiryDate,
            leadId: _leadIdForRequest(lookups),
            salesId: _salesIdForRequest(),
            paymentTermId: _paymentTermId ?? '',
            description: _notesCtrl.text.trim(),
            lineItems: List<SalesOrderLineItem>.from(_items),
            deletedLineItemIds: List<String>.from(_deletedLineItemIds),
          ),
        );
      } else {
        saved = await repo.createQuotation(
          QuotationCreateRequest(
            customerId: customerId,
            currencyId: _currencyId ?? lookups.baseCurrencyId,
            dateStart: _startDate,
            dateExpired: _expiryDate,
            leadId: _leadIdForRequest(lookups),
            salesId: _salesIdForRequest(),
            paymentTermId: _paymentTermId ?? '',
            description: _notesCtrl.text.trim(),
            vendorOrCustomerName: customerName,
            lineItems: List<SalesOrderLineItem>.from(_items),
          ),
        );
      }
      if (!mounted) return;
      Navigator.pop(context, saved);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }

  String? _customerOptionName(String customerId) {
    for (final option in _customerOptions()) {
      if (option.id == customerId) return option.name;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : const Color(0xFFF9F9FF);
    final lookups = _lookups;
    final currencyLabel =
        lookups?.optionById(lookups.currencies, _currencyId ?? '')?.name ??
        'EGP';
    final needsCustomer = (_customerId?.trim() ?? '').isEmpty;
    final title = _isEdit ? l10n.editQuotation : l10n.addNewQuotation;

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
              body: _loadingLookups
                  ? const Center(child: CircularProgressIndicator())
                  : _loadError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_loadError!),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: () {
                                final customerId = _customerId?.trim() ?? '';
                                if (customerId.isEmpty) {
                                  _bootstrapCustomers();
                                  return;
                                }
                                _loadForCustomer(customerId);
                              },
                              child: Text(l10n.retry),
                            ),
                          ],
                        ),
                      ),
                    )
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
                        const SizedBox(height: 12),
                        if (needsCustomer && lookups == null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              l10n.selectCustomerHint,
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                          ),
                        if (lookups != null)
                          AddQuotationFields(
                            startDate: _startDate,
                            expiryDate: _expiryDate,
                            currencyId: _currencyId,
                            customerId: _customerId,
                            leadId: _leadId,
                            salesId: _salesId,
                            paymentTermId: _paymentTermId,
                            currencies: lookups.currencies,
                            customers: _customerOptions(),
                            customersPageNumber: _customersPageNumber,
                            customersHasNextPage: _customersHasNextPage,
                            loadCustomersPage: _loadCustomersPage,
                            leads: _leadOptions(lookups),
                            salesUsers: _salesUsers,
                            salesUsersPageNumber: _salesUsersPageNumber,
                            salesUsersHasNextPage: _salesUsersHasNextPage,
                            loadSalesUsersPage: _loadSalesUsersPage,
                            paymentTerms: lookups.paymentTerms,
                            lockLead: widget.leadPrefill != null,
                            showLead: _mustChooseLead(lookups),
                            onPickStart: () => _pickDate(start: true),
                            onPickExpiry: () => _pickDate(start: false),
                            onCurrency: (v) => setState(() => _currencyId = v),
                            onCustomerSelected: _onCustomerSelected,
                            onCreateCustomer: _openCreateCustomer,
                            onCustomersPageLoaded: _onCustomersPageLoaded,
                            onLead: (v) => setState(() => _leadId = v),
                            onSalesUserSelected: _onSalesUserSelected,
                            onSalesUsersPageLoaded: _onSalesUsersPageLoaded,
                            onPaymentTerm: (v) =>
                                setState(() => _paymentTermId = v),
                          ),
                        if (lookups != null) ...[
                          const SizedBox(height: 20),
                          Divider(
                            color: scheme.outlineVariant.withValues(
                              alpha: 0.35,
                            ),
                          ),
                          const SizedBox(height: 12),
                          AddQuotationItemsSection(
                            items: _items,
                            currency: currencyLabel,
                            onAdd: () => _editItem(),
                            onEdit: (i) => _editItem(index: i),
                            onDelete: _deleteItem,
                          ),
                          const SizedBox(height: 14),
                          AddQuotationNotesField(controller: _notesCtrl),
                          const SizedBox(height: 20),
                          SalesActionsRow(
                            primaryLabel: _saving
                                ? l10n.loading
                                : (_isEdit ? l10n.saveQuotation : l10n.save),
                            secondaryLabel: l10n.discard,
                            onPrimary: _saving ? () {} : _save,
                            onSecondary: () => Navigator.pop(context),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  List<QuotationLookupOption> _customerOptions() {
    final options = List<QuotationLookupOption>.from(_customers);
    final initial = widget.initial;
    if (initial != null) {
      final id = initial.customerId?.trim() ?? '';
      if (id.isNotEmpty && !_hasCustomer(options, id)) {
        options.insert(
          0,
          QuotationLookupOption(id: id, name: initial.customerName),
        );
      }
    }
    final prefill = widget.leadPrefill;
    if (prefill != null && prefill.customerId.trim().isNotEmpty) {
      if (!_hasCustomer(options, prefill.customerId)) {
        options.insert(
          0,
          QuotationLookupOption(
            id: prefill.customerId,
            name: prefill.customerName,
          ),
        );
      }
    }
    return options;
  }

  bool _hasCustomer(List<QuotationLookupOption> options, String id) {
    for (final option in options) {
      if (option.id == id) return true;
    }
    return false;
  }

  String _leadIdForRequest(QuotationFormLookups lookups) {
    if (!_mustChooseLead(lookups) && widget.leadPrefill == null) return '';
    return _leadId ?? '';
  }

  List<QuotationLookupOption> _leadOptions(QuotationFormLookups lookups) {
    final options = List<QuotationLookupOption>.from(lookups.leads);
    final extra = _selectedLeadOption();
    if (extra == null) return options;
    final alreadyListed = options.any((lead) => lead.id == extra.id);
    if (alreadyListed) return options;
    return [extra, ...options];
  }

  QuotationLookupOption? _selectedLeadOption() {
    final prefill = widget.leadPrefill;
    if (prefill != null && prefill.leadId.trim().isNotEmpty) {
      return QuotationLookupOption(
        id: prefill.leadId,
        name: prefill.leadName.trim().isEmpty
            ? prefill.customerName
            : prefill.leadName,
      );
    }
    final initial = widget.initial;
    final leadId = initial?.leadId?.trim() ?? '';
    if (leadId.isEmpty) return null;
    final leadName = initial?.leadName?.trim() ?? '';
    return QuotationLookupOption(
      id: leadId,
      name: leadName.isEmpty ? (initial?.customerName ?? leadId) : leadName,
    );
  }
}
