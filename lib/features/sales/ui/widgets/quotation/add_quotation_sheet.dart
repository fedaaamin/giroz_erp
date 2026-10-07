import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/repos/crm_repository.dart';
import 'package:giroz_erp/features/sales/data/models/quotation.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_create_request.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_form_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lead_prefill.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_actions_row.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_sheet_handle.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation_fields.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation_items_section.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation_line_item_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation_notes_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<Quotation?> showAddQuotationSheet(
  BuildContext context, {
  QuotationLeadPrefill? leadPrefill,
}) {
  return showModalBottomSheet<Quotation>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => AddQuotationSheet(leadPrefill: leadPrefill),
  );
}

class AddQuotationSheet extends StatefulWidget {
  const AddQuotationSheet({super.key, this.leadPrefill});

  final QuotationLeadPrefill? leadPrefill;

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
  String? _paymentMethodId;
  final _notesCtrl = TextEditingController();
  final List<SalesOrderLineItem> _items = [];
  final List<QuotationCatalogItem> _catalogItems = [];

  QuotationFormLookups? _lookups;
  List<QuotationLookupOption> _salesUsers = const [];
  bool _loadingLookups = true;
  bool _saving = false;
  String? _loadError;
  int _itemsPageNumber = 0;
  bool _hasNextItemsPage = false;

  @override
  void initState() {
    super.initState();
    final prefill = widget.leadPrefill;
    if (prefill != null) {
      _customerId =
          prefill.customerId.trim().isEmpty ? null : prefill.customerId;
      _leadId = prefill.leadId.trim().isEmpty ? null : prefill.leadId;
      // SalesId must be user id, never display name (e.g. "admin").
      _salesId = prefill.assignedUserId.trim().isEmpty
          ? null
          : prefill.assignedUserId.trim();
    }
    final customerId = _customerId?.trim() ?? '';
    _loadSalesUsers();
    if (customerId.isEmpty) {
      _bootstrapCustomers();
    } else {
      _loadForCustomer(customerId);
    }
  }

  Future<void> _loadSalesUsers() async {
    try {
      final lookups = await sl<CrmRepository>().getLeadLookups();
      if (!mounted) return;
      final options = _salesUsersWithPrefill(lookups.salesUsers);
      setState(() {
        _salesUsers = options;
        _salesId = _resolveSalesId(options);
      });
    } catch (_) {
      if (!mounted) return;
      final options = _salesUsersWithPrefill(const []);
      setState(() {
        _salesUsers = options;
        _salesId = _resolveSalesId(options);
      });
    }
  }

  /// Prefill assigned user by id; if only name known, map name → lookup id.
  String? _resolveSalesId(List<QuotationLookupOption> options) {
    if (options.isEmpty) return null;

    final current = _salesId?.trim() ?? '';
    if (current.isNotEmpty) {
      for (final option in options) {
        if (option.id == current) return option.id;
      }
      final currentLower = current.toLowerCase();
      for (final option in options) {
        if (option.name.trim().toLowerCase() == currentLower) return option.id;
      }
    }

    final prefillName = widget.leadPrefill?.associatedBy?.trim().toLowerCase();
    if (prefillName == null || prefillName.isEmpty) return null;
    for (final option in options) {
      if (option.name.trim().toLowerCase() == prefillName) return option.id;
    }
    for (final option in options) {
      if (option.name.trim().toLowerCase().contains(prefillName)) {
        return option.id;
      }
    }
    return null;
  }

  List<QuotationLookupOption> _salesUsersWithPrefill(
    List<CrmNamedOption> salesUsers,
  ) {
    return [
      for (final user in salesUsers)
        if (user.id.trim().isNotEmpty)
          QuotationLookupOption(id: user.id, name: user.name),
    ];
  }

  /// Loads form-data only so user can pick a customer, then full load.
  Future<void> _bootstrapCustomers() async {
    setState(() {
      _loadingLookups = true;
      _loadError = null;
    });
    try {
      final lookups = await sl<SalesRepository>().getQuotationFormLookups(
        customerId: '',
      );
      if (!mounted) return;
      setState(() {
        _lookups = lookups;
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
      final lookups = await repo.getQuotationFormLookups(
        customerId: customerId,
      );
      final page = await repo.getQuotationItems(
        customerId: customerId,
        pageNumber: 1,
        pageSize: 20,
      );
      if (!mounted) return;
      setState(() {
        _lookups = lookups;
        _catalogItems
          ..clear()
          ..addAll(page.items);
        _itemsPageNumber = page.pageNumber;
        _hasNextItemsPage = page.hasNextPage;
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

  void _applyDefaults(QuotationFormLookups lookups) {
    _currencyId ??= lookups.baseCurrencyId.isNotEmpty
        ? lookups.baseCurrencyId
        : (lookups.currencies.isEmpty ? null : lookups.currencies.first.id);
    if (_paymentTermId == null || _paymentTermId!.trim().isEmpty) {
      _paymentTermId =
          lookups.paymentTerms.isEmpty ? null : lookups.paymentTerms.first.id;
    }
    if (_paymentMethodId == null || _paymentMethodId!.trim().isEmpty) {
      _paymentMethodId = lookups.paymentMethods.isEmpty
          ? null
          : lookups.paymentMethods.first.id;
    }
  }

  Future<void> _onCustomerChanged(String? value) async {
    setState(() {
      _customerId = value;
      _items.clear();
      _catalogItems.clear();
      _lookups = null;
      _hasNextItemsPage = false;
      _itemsPageNumber = 0;
    });
    final customerId = value?.trim() ?? '';
    if (customerId.isEmpty) return;
    await _loadForCustomer(customerId);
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

  Future<void> _editItem({int? index}) async {
    final lookups = _lookups;
    if (lookups == null) return;
    final customerId = _customerId?.trim() ?? '';
    if (customerId.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).selectCustomerHint)),
        );
      return;
    }
    final currencyName = lookups
            .optionById(lookups.currencies, _currencyId ?? '')
            ?.name ??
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
    if (widget.leadPrefill != null) {
      final leadId = _leadId?.trim() ?? '';
      if (leadId.isEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.selectLead)));
        return;
      }
    }
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.addItem)));
      return;
    }

    final customerName =
        lookups.optionById(lookups.customers, customerId)?.name ??
            widget.leadPrefill?.customerName ??
            '';

    final request = QuotationCreateRequest(
      customerId: customerId,
      currencyId: _currencyId ?? lookups.baseCurrencyId,
      dateStart: _startDate,
      dateExpired: _expiryDate,
      leadId: _leadId ?? '',
      salesId: _resolveSalesId(_salesUsers) ?? '',
      paymentTermId: _paymentTermId ?? '',
      paymentMethodId: _paymentMethodId ?? '',
      description: _notesCtrl.text.trim(),
      vendorOrCustomerName: customerName,
      lineItems: List<SalesOrderLineItem>.from(_items),
    );

    setState(() => _saving = true);
    try {
      final created = await sl<SalesRepository>().createQuotation(request);
      if (!mounted) return;
      Navigator.pop(context, created);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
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
            child: _loadingLookups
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
                                  l10n.addNewQuotation,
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
                                style: TextStyle(
                                  color: scheme.onSurfaceVariant,
                                ),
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
                              paymentMethodId: _paymentMethodId,
                              currencies: lookups.currencies,
                              customers: _customerOptions(lookups),
                              leads: _leadOptions(),
                              salesUsers: _salesUsers,
                              paymentTerms: lookups.paymentTerms,
                              paymentMethods: lookups.paymentMethods,
                              lockLead: widget.leadPrefill != null,
                              onPickStart: () => _pickDate(start: true),
                              onPickExpiry: () => _pickDate(start: false),
                              onCurrency: (v) =>
                                  setState(() => _currencyId = v),
                              onCustomer: _onCustomerChanged,
                              onLead: (v) => setState(() => _leadId = v),
                              onSalesUser: (v) =>
                                  setState(() => _salesId = v),
                              onPaymentTerm: (v) =>
                                  setState(() => _paymentTermId = v),
                              onPaymentMethod: (v) =>
                                  setState(() => _paymentMethodId = v),
                            ),
                          if (lookups != null) ...[
                            const SizedBox(height: 20),
                            Divider(
                              color: scheme.outlineVariant
                                  .withValues(alpha: 0.35),
                            ),
                            const SizedBox(height: 12),
                            AddQuotationItemsSection(
                              items: _items,
                              currency: currencyLabel,
                              onAdd: () => _editItem(),
                              onEdit: (i) => _editItem(index: i),
                              onDelete: (i) =>
                                  setState(() => _items.removeAt(i)),
                            ),
                            const SizedBox(height: 14),
                            AddQuotationNotesField(controller: _notesCtrl),
                            const SizedBox(height: 20),
                            SalesActionsRow(
                              primaryLabel: _saving
                                  ? l10n.loading
                                  : l10n.saveQuotation,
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
    );
  }

  List<QuotationLookupOption> _customerOptions(QuotationFormLookups lookups) {
    final prefill = widget.leadPrefill;
    if (prefill == null || prefill.customerId.trim().isEmpty) {
      return lookups.customers;
    }
    final existing = lookups.optionById(lookups.customers, prefill.customerId);
    if (existing != null) return lookups.customers;
    return [
      QuotationLookupOption(
        id: prefill.customerId,
        name: prefill.customerName,
      ),
      ...lookups.customers,
    ];
  }

  List<QuotationLookupOption> _leadOptions() {
    final prefill = widget.leadPrefill;
    if (prefill == null || prefill.leadId.trim().isEmpty) return const [];
    return [
      QuotationLookupOption(
        id: prefill.leadId,
        name: prefill.leadName.trim().isEmpty
            ? prefill.customerName
            : prefill.leadName,
      ),
    ];
  }

}
