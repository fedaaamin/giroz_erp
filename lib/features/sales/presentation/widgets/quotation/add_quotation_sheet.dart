import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation_lead_prefill.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/add_sales_order_line_item_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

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
    builder: (_) => _AddQuotationSheet(leadPrefill: leadPrefill),
  );
}

class _AddQuotationSheet extends StatefulWidget {
  const _AddQuotationSheet({this.leadPrefill});

  final QuotationLeadPrefill? leadPrefill;

  @override
  State<_AddQuotationSheet> createState() => _AddQuotationSheetState();
}

class _AddQuotationSheetState extends State<_AddQuotationSheet> {
  DateTime _startDate = DateTime.now();
  DateTime _expiryDate = DateTime.now().add(const Duration(days: 14));
  String _currency = 'EGP';
  String _status = 'Draft';
  String? _customer;
  String? _lead;
  String? _associatedBy;
  String? _paymentTerm;
  final _notesCtrl = TextEditingController();
  final List<SalesOrderLineItem> _items = [];

  List<String> get _customerOptions {
    final set = <String>{...QuotationsCubit.customers};
    final customer = _customer;
    if (customer != null && customer.trim().isNotEmpty) {
      set.add(customer.trim());
    }
    return set.toList()..sort();
  }

  List<String> get _userOptions {
    final set = <String>{...QuotationsCubit.users};
    final user = _associatedBy;
    if (user != null && user.trim().isNotEmpty) {
      set.add(user.trim());
    }
    return set.toList()..sort();
  }

  @override
  void initState() {
    super.initState();
    final prefill = widget.leadPrefill;
    if (prefill == null) return;

    if (prefill.customerName.trim().isNotEmpty) {
      _customer = prefill.customerName.trim();
    }
    if (prefill.leadName.trim().isNotEmpty) {
      _lead = prefill.leadName.trim();
    }
    if (prefill.associatedBy?.trim().isNotEmpty ?? false) {
      _associatedBy = prefill.associatedBy!.trim();
    }
    final amount = prefill.estimatedAmount;
    if (amount != null && amount > 0) {
      _items.add(
        SalesOrderLineItem(
          name: 'Estimated value',
          quantity: 1,
          unit: 'EA',
          unitPrice: amount,
        ),
      );
    }
  }

  double get _total =>
      _items.fold<double>(0, (sum, item) => sum + item.total);

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool start}) async {
    final initial = start ? _startDate : _expiryDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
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

  Future<void> _addItem() async {
    final item = await showAddSalesOrderLineItemSheet(
      context: context,
      currency: _currency,
    );
    if (item == null || !mounted) return;
    setState(() => _items.add(item));
  }

  Future<void> _editItem(int index) async {
    final item = await showAddSalesOrderLineItemSheet(
      context: context,
      currency: _currency,
      initial: _items[index],
    );
    if (item == null || !mounted) return;
    setState(() => _items[index] = item);
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    if (_customer == null || _customer!.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.selectCustomerHint)));
      return;
    }
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    Navigator.pop(
      context,
      Quotation(
        id: 'q_$id',
        number: 'QTN-${id.substring(id.length - 4)}',
        customerName: _customer!,
        amount: _total,
        status: _status,
        createdAt: _startDate,
        expiryDate: _expiryDate,
        currency: _currency,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        associatedBy: _associatedBy,
        leadName: _lead,
        paymentTerm: _paymentTerm,
        lineItems: List<SalesOrderLineItem>.from(_items),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final surface = isDark ? scheme.surface : const Color(0xFFF9F9FF);
    final dateFmt = DateFormat.yMMMd();

    InputDecoration fieldDeco() => InputDecoration(
          filled: true,
          fillColor: isDark ? scheme.surfaceContainerLowest : Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        );

    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            text.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: scheme.onSurfaceVariant,
            ),
          ),
        );

    Widget dateField({
      required String title,
      required DateTime value,
      required VoidCallback onTap,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label(title),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: fieldDeco(),
                child: Text(dateFmt.format(value)),
              ),
            ),
          ),
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.addNewQuotation,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color:
                              isDark ? scheme.onSurface : AppColors.onSurface,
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
                Row(
                  children: [
                    Expanded(
                      child: dateField(
                        title: l10n.startDate,
                        value: _startDate,
                        onTap: () => _pickDate(start: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: dateField(
                        title: l10n.expiredDate,
                        value: _expiryDate,
                        onTap: () => _pickDate(start: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          label(l10n.quotationCurrency),
                          DropdownButtonFormField<String>(
                            initialValue: _currency,
                            decoration: fieldDeco(),
                            items: QuotationsCubit.currencies
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _currency = v);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          label(l10n.quotationStatus),
                          DropdownButtonFormField<String>(
                            initialValue: _status,
                            decoration: fieldDeco(),
                            items: QuotationsCubit.statuses
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s.toUpperCase()),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _status = v);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                label(l10n.customerName),
                DropdownButtonFormField<String>(
                  initialValue: _customer,
                  decoration: fieldDeco().copyWith(
                    hintText: l10n.selectCustomer,
                  ),
                  items: _customerOptions
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _customer = v),
                ),
                const SizedBox(height: 14),
                label(l10n.lead),
                DropdownButtonFormField<String>(
                  initialValue: _lead,
                  decoration: fieldDeco().copyWith(hintText: l10n.selectLead),
                  items: {
                    if (_lead != null && _lead!.trim().isNotEmpty) _lead!.trim(),
                    ..._customerOptions,
                  }
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _lead = v),
                ),
                const SizedBox(height: 14),
                label(l10n.associatedBy),
                DropdownButtonFormField<String>(
                  initialValue: _associatedBy,
                  decoration: fieldDeco().copyWith(hintText: l10n.selectUser),
                  items: _userOptions
                      .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                      .toList(),
                  onChanged: (v) => setState(() => _associatedBy = v),
                ),
                const SizedBox(height: 14),
                label(l10n.paymentTerms),
                DropdownButtonFormField<String>(
                  initialValue: _paymentTerm,
                  decoration: fieldDeco().copyWith(
                    hintText: l10n.paymentTerms,
                  ),
                  items: QuotationsCubit.paymentTerms
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _paymentTerm = v),
                ),
                const SizedBox(height: 14),
                label(l10n.paymentMethod),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? scheme.surfaceContainerLow
                        : const Color(0xFFF4F3FA),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.userLacksPaymentMethod,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Divider(
                  color: scheme.outlineVariant.withValues(alpha: 0.35),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.lineItems,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color:
                              isDark ? scheme.onSurface : AppColors.onSurface,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _addItem,
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.addItem.toUpperCase()),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.secondary,
                        textStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_items.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isDark
                          ? scheme.surfaceContainerLow
                          : const Color(0xFFF4F3FA),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 40,
                          color:
                              scheme.onSurfaceVariant.withValues(alpha: 0.4),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.noItemsAddedYet,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  )
                else
                  ...List.generate(_items.length, (index) {
                    final item = _items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: isDark
                            ? scheme.surfaceContainerLow
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color:
                                  scheme.outlineVariant.withValues(alpha: 0.35),
                            ),
                          ),
                          onTap: () => _editItem(index),
                          title: Text(
                            item.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${item.quantity} ${item.unit} × ${NumberFormat('#,##0.00').format(item.unitPrice)}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                NumberFormat('#,##0.00').format(item.total),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.secondary,
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.delete,
                                onPressed: () =>
                                    setState(() => _items.removeAt(index)),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: scheme.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? scheme.surfaceContainerHighest.withValues(alpha: 0.3)
                        : const Color(0xFFE3E2E9).withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        l10n.totalAmount.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${NumberFormat('#,##0.00').format(_total)} $_currency',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color:
                              isDark ? scheme.onSurface : AppColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                label(l10n.internalNotes),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 4,
                  decoration: fieldDeco().copyWith(
                    hintText: l10n.specialInstructionsHint,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: _save,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            l10n.saveQuotation.toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: () => Navigator.pop(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: isDark
                                ? scheme.surfaceContainerHigh
                                : const Color(0xFFE9E7EF),
                            foregroundColor: scheme.onSurface,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            l10n.discard.toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
