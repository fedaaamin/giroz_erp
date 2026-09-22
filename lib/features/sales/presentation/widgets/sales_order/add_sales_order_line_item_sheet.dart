import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/line_item/add_sales_order_line_item_form.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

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
    _qtyCtrl = TextEditingController(text: (initial?.quantity ?? 1).toString());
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
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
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
                child: AddSalesOrderLineItemForm(
                  nameCtrl: _nameCtrl,
                  skuCtrl: _skuCtrl,
                  descCtrl: _descCtrl,
                  qtyCtrl: _qtyCtrl,
                  priceCtrl: _priceCtrl,
                  discountCtrl: _discountCtrl,
                  unit: _unit,
                  units: _units,
                  currency: widget.currency,
                  subtotal: _subtotal,
                  discountAmount: _discountAmount,
                  total: _total,
                  onUnit: (v) => setState(() => _unit = v),
                  onChanged: () => setState(() {}),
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
}
