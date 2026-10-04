import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/storage/token_storage.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/quotation.dart';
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

  QuotationFormLookups? _lookups;
  bool _loadingLookups = true;
  bool _saving = false;
  String? _loadError;

  double get _total => _items.fold<double>(0, (sum, item) => sum + item.total);

  @override
  void initState() {
    super.initState();
    _loadLookups();
  }

  Future<void> _loadLookups() async {
    try {
      final lookups = await sl<SalesRepository>().getQuotationFormLookups();
      if (!mounted) return;
      setState(() {
        _lookups = lookups;
        _loadingLookups = false;
        _applyPrefill(lookups);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingLookups = false;
        _loadError = AppLocalizations.of(context).errorGeneric;
      });
    }
  }

  void _applyPrefill(QuotationFormLookups lookups) {
    _currencyId = lookups.baseCurrencyId.isNotEmpty
        ? lookups.baseCurrencyId
        : (lookups.currencies.isEmpty ? null : lookups.currencies.first.id);

    final prefill = widget.leadPrefill;
    if (prefill == null) return;

    _customerId = prefill.customerId.trim().isEmpty ? null : prefill.customerId;
    _leadId = prefill.leadId.trim().isEmpty ? null : prefill.leadId;
    _salesId = _idIfKnown(lookups.salesUsers, prefill.assignedUserId);
    if (_salesId == null && (prefill.associatedBy?.trim().isNotEmpty ?? false)) {
      _salesId = _idByName(lookups.salesUsers, prefill.associatedBy!);
    }
  }

  String? _idIfKnown(List<QuotationLookupOption> options, String id) {
    if (id.trim().isEmpty) return null;
    for (final option in options) {
      if (option.id == id) return id;
    }
    return null;
  }

  String? _idByName(List<QuotationLookupOption> options, String name) {
    final key = name.trim().toLowerCase();
    if (key.isEmpty) return null;
    for (final option in options) {
      if (option.name.toLowerCase().contains(key)) return option.id;
    }
    return null;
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
    final currencyName = lookups.optionById(lookups.currencies, _currencyId ?? '')
            ?.name ??
        'EGP';
    final item = await showAddQuotationLineItemSheet(
      context: context,
      items: lookups.items,
      unitMeasures: lookups.unitMeasures,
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
    final leadId = _leadId?.trim() ?? '';
    if (leadId.isEmpty || leadId == 'CreateNewLead') {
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

    final companyId = sl<TokenStorage>().companyId?.trim() ?? '';
    final customerName =
        lookups.optionById(lookups.customers, customerId)?.name ??
            widget.leadPrefill?.customerName ??
            '';

    final request = QuotationCreateRequest(
      customerId: customerId,
      currencyId: _currencyId ?? lookups.baseCurrencyId,
      dateStart: _startDate,
      dateExpired: _expiryDate,
      quotationEntityStatusId: lookups.draftStatusId,
      leadId: leadId,
      companyId: companyId,
      salesId: _salesId ?? '',
      paymentTermId: _paymentTermId ?? '',
      paymentMethodId: _paymentMethodId ?? '',
      description: _notesCtrl.text.trim(),
      vendorOrCustomerName: customerName,
      isCrm: widget.leadPrefill != null,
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
                : _loadError != null || lookups == null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_loadError ?? l10n.errorGeneric),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () {
                                  setState(() {
                                    _loadingLookups = true;
                                    _loadError = null;
                                  });
                                  _loadLookups();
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
                            leads: _leadOptions(lookups),
                            salesUsers: lookups.salesUsers,
                            paymentTerms: lookups.paymentTerms,
                            paymentMethods: lookups.paymentMethods,
                            lockLead: widget.leadPrefill != null,
                            onPickStart: () => _pickDate(start: true),
                            onPickExpiry: () => _pickDate(start: false),
                            onCurrency: (v) => setState(() => _currencyId = v),
                            onCustomer: (v) => setState(() => _customerId = v),
                            onLead: (v) => setState(() => _leadId = v),
                            onSalesUser: (v) => setState(() => _salesId = v),
                            onPaymentTerm: (v) =>
                                setState(() => _paymentTermId = v),
                            onPaymentMethod: (v) =>
                                setState(() => _paymentMethodId = v),
                          ),
                          const SizedBox(height: 20),
                          Divider(
                            color: scheme.outlineVariant.withValues(alpha: 0.35),
                          ),
                          const SizedBox(height: 12),
                          AddQuotationItemsSection(
                            items: _items,
                            currency: currencyLabel,
                            total: _total,
                            onAdd: () => _editItem(),
                            onEdit: (i) => _editItem(index: i),
                            onDelete: (i) => setState(() => _items.removeAt(i)),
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

  List<QuotationLookupOption> _leadOptions(QuotationFormLookups lookups) {
    final prefill = widget.leadPrefill;
    if (prefill == null) {
      return [
        for (final lead in lookups.leads)
          if (lead.id != 'CreateNewLead') lead,
      ];
    }
    final existing = lookups.optionById(lookups.leads, prefill.leadId);
    if (existing != null) return [existing];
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
