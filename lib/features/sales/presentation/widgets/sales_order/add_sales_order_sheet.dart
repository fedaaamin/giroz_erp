import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/orders_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/add_sales_order_line_item_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

Future<SalesOrder?> showAddSalesOrderSheet(
  BuildContext context, {
  SalesOrder? initial,
}) {
  return showDialog<SalesOrder>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (context) => AddSalesOrderSheet(initial: initial),
  );
}

class AddSalesOrderSheet extends StatefulWidget {
  const AddSalesOrderSheet({super.key, this.initial});

  final SalesOrder? initial;

  @override
  State<AddSalesOrderSheet> createState() => _AddSalesOrderSheetState();
}

class _AddSalesOrderSheetState extends State<AddSalesOrderSheet> {
  String? _customer;
  String? _status = 'Draft';
  String _currency = 'EGP';
  String? _paymentTerms = 'Net 30';
  String? _salesRep;
  DateTime _orderDate = DateTime.now();
  DateTime? _expectedDelivery;
  late final TextEditingController _quotationCtrl;
  late final TextEditingController _notesCtrl;
  late final List<SalesOrderLineItem> _lineItems;
  double _taxPercent = 14;
  double _shippingFee = 250;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _customer = initial?.customerName;
    _status = initial?.status ?? 'Draft';
    _currency = initial?.currency ?? 'EGP';
    _paymentTerms = initial?.paymentTerms ?? 'Net 30';
    _salesRep = initial?.salesRep;
    _orderDate = initial?.orderDate ?? DateTime.now();
    _expectedDelivery = initial?.expectedDelivery;
    _quotationCtrl = TextEditingController(text: initial?.quotationNumber ?? '');
    _notesCtrl = TextEditingController(text: initial?.notes ?? '');
    _lineItems = List<SalesOrderLineItem>.from(initial?.lineItems ?? const []);
    _taxPercent = initial?.taxPercent ?? 14;
    _shippingFee = initial?.shippingFee ?? 250;
  }

  @override
  void dispose() {
    _quotationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _addOrEditItem({int? index}) async {
    final initial = index == null ? null : _lineItems[index];
    final result = await showAddSalesOrderLineItemSheet(
      context: context,
      initial: initial,
      currency: _currency,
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
    if (picked == null) return;
    setState(() {
      if (expected) {
        _expectedDelivery = picked;
      } else {
        _orderDate = picked;
      }
    });
  }

  void _create() {
    if (_customer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).selectCustomer)),
      );
      return;
    }
    final initial = widget.initial;
    final id = initial?.id ??
        DateTime.now().millisecondsSinceEpoch.toString();
    final number = initial?.number ?? 'SO-${id.substring(id.length - 4)}';
    final itemsSubtotal =
        _lineItems.fold<double>(0, (sum, e) => sum + e.total);
    final taxAmount = itemsSubtotal * (_taxPercent / 100);
    final grandTotal = itemsSubtotal + taxAmount + _shippingFee;
    Navigator.pop(
      context,
      SalesOrder(
        id: id,
        number: number,
        customerName: _customer!,
        amount: grandTotal,
        status: _status ?? 'Draft',
        orderDate: _orderDate,
        quotationNumber: _quotationCtrl.text.trim().isEmpty
            ? null
            : _quotationCtrl.text.trim(),
        currency: _currency,
        salesRep: _salesRep,
        paymentTerms: _paymentTerms,
        expectedDelivery: _expectedDelivery,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        lineItems: List.unmodifiable(_lineItems),
        taxPercent: _taxPercent,
        shippingFee: _shippingFee,
        primaryContact: initial?.primaryContact,
        billingAddress: initial?.billingAddress,
        shippingAddress: initial?.shippingAddress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : const Color(0xFFF8F9FF);
    final dateFmt = DateFormat.yMMMd();

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEdit ? l10n.editOrder : l10n.addNewSalesOrder,
                      style: TextStyle(
                        fontSize: 20,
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
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Label(l10n.selectCustomer),
                    _DropdownField<String?>(
                      value: _customer,
                      hint: l10n.selectCustomerHint,
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(l10n.selectCustomerHint),
                        ),
                        ...OrdersCubit.customers.map(
                          (e) => DropdownMenuItem(value: e, child: Text(e)),
                        ),
                      ],
                      onChanged: (v) => setState(() => _customer = v),
                    ),
                    const SizedBox(height: 14),
                    _Label(l10n.quotationNumberOptional),
                    TextField(
                      controller: _quotationCtrl,
                      decoration: _fieldDecoration(
                        scheme,
                        isDark,
                        hint: 'e.g. QTN-8826',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Label(l10n.orderDate),
                              _DateButton(
                                label: dateFmt.format(_orderDate),
                                onTap: () => _pickDate(expected: false),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Label(l10n.expectedDelivery),
                              _DateButton(
                                label: _expectedDelivery == null
                                    ? '—'
                                    : dateFmt.format(_expectedDelivery!),
                                onTap: () => _pickDate(expected: true),
                              ),
                            ],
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
                              _Label(l10n.status),
                              _DropdownField<String?>(
                                value: _status,
                                hint: l10n.status,
                                items: OrdersCubit.statuses
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _status = v),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Label(l10n.salesOrderCurrency),
                              _DropdownField<String>(
                                value: _currency,
                                hint: l10n.salesOrderCurrency,
                                items: OrdersCubit.currencies
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _currency = v);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _Label(l10n.paymentTerms),
                    _DropdownField<String?>(
                      value: _paymentTerms,
                      hint: l10n.paymentTerms,
                      items: OrdersCubit.paymentTerms
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _paymentTerms = v),
                    ),
                    const SizedBox(height: 14),
                    _Label(l10n.associatedBy),
                    _DropdownField<String?>(
                      value: _salesRep,
                      hint: l10n.selectRepresentative,
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(l10n.selectRepresentative),
                        ),
                        ...OrdersCubit.salesReps.map(
                          (e) => DropdownMenuItem(value: e, child: Text(e)),
                        ),
                      ],
                      onChanged: (v) => setState(() => _salesRep = v),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _Label(l10n.lineItems)),
                        TextButton.icon(
                          onPressed: () => _addOrEditItem(),
                          icon: const Icon(Icons.add_circle_outline, size: 18),
                          label: Text(l10n.addItem),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                    if (_lineItems.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest
                              .withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: scheme.outlineVariant.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 36,
                              color: scheme.outline,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.noItemsAddedYet,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: scheme.outline,
                              ),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      ..._lineItems.asMap().entries.map((entry) {
                        final i = entry.key;
                        final item = entry.value;
                        final money = NumberFormat('#,##0.00');
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Material(
                            color: isDark ? scheme.surface : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: () => _addOrEditItem(index: i),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: scheme.outlineVariant
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: AppColors.secondary
                                            .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.inventory_2_outlined,
                                        size: 18,
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          if (item.sku != null)
                                            Text(
                                              item.sku!,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: scheme.onSurfaceVariant,
                                              ),
                                            ),
                                          if (item.description != null)
                                            Text(
                                              item.description!,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: scheme.onSurfaceVariant,
                                              ),
                                            ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${item.quantity} ${item.unit} × ${money.format(item.unitPrice)}'
                                            '${item.discountPercent > 0 ? ' (−${item.discountPercent.toStringAsFixed(0)}%)' : ''}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${money.format(item.total)} $_currency',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: l10n.delete,
                                          onPressed: () => setState(
                                            () => _lineItems.removeAt(i),
                                          ),
                                          icon: Icon(
                                            Icons.delete_outline_rounded,
                                            color: AppColors.danger
                                                .withValues(alpha: 0.9),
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
                      }),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          '${l10n.totalAmount}: ${NumberFormat('#,##0.00').format(_lineItems.fold<double>(0, (s, e) => s + e.total))} $_currency',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    _Label(l10n.internalNotes),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      decoration: _fieldDecoration(
                        scheme,
                        isDark,
                        hint: l10n.specialInstructionsHint,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.surfaceContainerHighest,
                        foregroundColor: scheme.onSurface,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        l10n.cancel,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _create,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _isEdit ? l10n.save : l10n.createOrder,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(
    ColorScheme scheme,
    bool isDark, {
    String? hint,
  }) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: isDark ? scheme.surface : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.secondary, width: 1.6),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 0.6,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.outline,
        ),
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? scheme.surface : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: isDark ? scheme.surface : Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.secondary, width: 1.6),
        ),
      ),
      hint: Text(hint),
      items: items,
      onChanged: onChanged,
    );
  }
}
