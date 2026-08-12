import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

Future<SalesOrderLineItem?> showAddSalesOrderLineItemSheet({
  required BuildContext context,
  SalesOrderLineItem? initial,
  String currency = 'EGP',
}) {
  return showDialog<SalesOrderLineItem>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => AddSalesOrderLineItemSheet(
      initial: initial,
      currency: currency,
    ),
  );
}

class AddSalesOrderLineItemSheet extends StatefulWidget {
  const AddSalesOrderLineItemSheet({
    super.key,
    this.initial,
    this.currency = 'EGP',
  });

  final SalesOrderLineItem? initial;
  final String currency;

  @override
  State<AddSalesOrderLineItemSheet> createState() =>
      _AddSalesOrderLineItemSheetState();
}

class _AddSalesOrderLineItemSheetState
    extends State<AddSalesOrderLineItemSheet> {
  static const _units = ['pcs', 'box', 'kg', 'm', 'set', 'hour'];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _skuCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _discountCtrl;
  late String _unit;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameCtrl = TextEditingController(text: initial?.name ?? '');
    _skuCtrl = TextEditingController(text: initial?.sku ?? '');
    _descCtrl = TextEditingController(text: initial?.description ?? '');
    _qtyCtrl = TextEditingController(
      text: (initial?.quantity ?? 1).toString(),
    );
    _priceCtrl = TextEditingController(
      text: initial == null ? '' : initial.unitPrice.toStringAsFixed(2),
    );
    _discountCtrl = TextEditingController(
      text: (initial?.discountPercent ?? 0).toStringAsFixed(0),
    );
    _unit = initial?.unit ?? 'pcs';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _skuCtrl.dispose();
    _descCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _discountCtrl.dispose();
    super.dispose();
  }

  double get _qty => double.tryParse(_qtyCtrl.text.trim()) ?? 0;
  double get _price => double.tryParse(_priceCtrl.text.trim()) ?? 0;
  double get _discount {
    final v = double.tryParse(_discountCtrl.text.trim()) ?? 0;
    return v.clamp(0, 100);
  }

  double get _subtotal => _qty * _price;
  double get _discountAmount => _subtotal * (_discount / 100);
  double get _total => _subtotal - _discountAmount;

  void _save() {
    final l10n = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.itemNameRequired)),
      );
      return;
    }
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.itemQuantityRequired)),
      );
      return;
    }
    if (_price < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.itemPriceRequired)),
      );
      return;
    }

    Navigator.pop(
      context,
      SalesOrderLineItem(
        name: name,
        sku: _skuCtrl.text.trim().isEmpty ? null : _skuCtrl.text.trim(),
        description:
            _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        quantity: qty,
        unit: _unit,
        unitPrice: _price,
        discountPercent: _discount,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : const Color(0xFFF8F9FF);
    final money = NumberFormat('#,##0.00');
    final isEdit = widget.initial != null;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 680),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isEdit ? l10n.editLineItem : l10n.addLineItem,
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
                    _Label(l10n.itemName),
                    TextField(
                      controller: _nameCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: _decoration(
                        scheme,
                        isDark,
                        hint: l10n.itemNameHint,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Label(l10n.itemSku),
                    TextField(
                      controller: _skuCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: _decoration(
                        scheme,
                        isDark,
                        hint: l10n.itemSkuHint,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Label(l10n.itemDescription),
                    TextField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration: _decoration(
                        scheme,
                        isDark,
                        hint: l10n.itemDescriptionHint,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Label(l10n.quantity),
                              TextField(
                                controller: _qtyCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                onChanged: (_) => setState(() {}),
                                decoration: _decoration(scheme, isDark),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Label(l10n.unit),
                              DropdownButtonFormField<String>(
                                initialValue: _unit,
                                isExpanded: true,
                                decoration: _decoration(scheme, isDark),
                                items: _units
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _unit = v);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Label(l10n.unitPrice),
                              TextField(
                                controller: _priceCtrl,
                                keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d{0,2}'),
                                  ),
                                ],
                                onChanged: (_) => setState(() {}),
                                decoration: _decoration(
                                  scheme,
                                  isDark,
                                  hint: '0.00',
                                  suffix: widget.currency,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Label(l10n.discountPercent),
                              TextField(
                                controller: _discountCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                onChanged: (_) => setState(() {}),
                                decoration: _decoration(
                                  scheme,
                                  isDark,
                                  hint: '0',
                                  suffix: '%',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? scheme.surfaceContainerHighest
                                .withValues(alpha: 0.45)
                            : const Color(0xFFF1F5FB),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          _TotalRow(
                            label: l10n.subtotal,
                            value:
                                '${money.format(_subtotal)} ${widget.currency}',
                          ),
                          const SizedBox(height: 6),
                          _TotalRow(
                            label: l10n.discount,
                            value:
                                '- ${money.format(_discountAmount)} ${widget.currency}',
                          ),
                          const Divider(height: 18),
                          _TotalRow(
                            label: l10n.lineTotal,
                            value:
                                '${money.format(_total)} ${widget.currency}',
                            emphasize: true,
                          ),
                        ],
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
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check_rounded, size: 20),
                      label: Text(
                        l10n.save,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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

  InputDecoration _decoration(
    ColorScheme scheme,
    bool isDark, {
    String? hint,
    String? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      suffixText: suffix,
      filled: true,
      fillColor: isDark ? scheme.surface : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
              color: emphasize ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
            fontSize: emphasize ? 16 : 13,
            color: scheme.onSurface,
          ),
        ),
      ],
    );
  }
}
