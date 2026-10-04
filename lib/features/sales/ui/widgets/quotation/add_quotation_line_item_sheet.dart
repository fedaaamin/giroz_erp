import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_dropdown_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<SalesOrderLineItem?> showAddQuotationLineItemSheet({
  required BuildContext context,
  required List<QuotationLookupOption> items,
  required List<QuotationLookupOption> unitMeasures,
  SalesOrderLineItem? initial,
  String currencyLabel = 'EGP',
}) {
  return showDialog<SalesOrderLineItem>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => AddQuotationLineItemSheet(
      items: items,
      unitMeasures: unitMeasures,
      initial: initial,
      currencyLabel: currencyLabel,
    ),
  );
}

class AddQuotationLineItemSheet extends StatefulWidget {
  const AddQuotationLineItemSheet({
    super.key,
    required this.items,
    required this.unitMeasures,
    this.initial,
    this.currencyLabel = 'EGP',
  });

  final List<QuotationLookupOption> items;
  final List<QuotationLookupOption> unitMeasures;
  final SalesOrderLineItem? initial;
  final String currencyLabel;

  @override
  State<AddQuotationLineItemSheet> createState() =>
      _AddQuotationLineItemSheetState();
}

class _AddQuotationLineItemSheetState extends State<AddQuotationLineItemSheet> {
  String? _itemId;
  String? _unitMeasureId;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _itemId = initial?.itemId.isNotEmpty == true ? initial!.itemId : null;
    _unitMeasureId = initial?.unitMeasureId.isNotEmpty == true
        ? initial!.unitMeasureId
        : (widget.unitMeasures.isEmpty ? null : widget.unitMeasures.first.id);
    _qtyCtrl = TextEditingController(text: (initial?.quantity ?? 1).toString());
    _priceCtrl = TextEditingController(
      text: initial == null ? '' : initial.unitPrice.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final itemId = _itemId?.trim() ?? '';
    if (itemId.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.addItem)));
      return;
    }
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    if (qty <= 0 || price < 0) return;

    var itemName = itemId;
    for (final option in widget.items) {
      if (option.id == itemId) {
        itemName = option.name;
        break;
      }
    }
    var unitName = 'pc';
    final unitId = _unitMeasureId ?? '';
    for (final option in widget.unitMeasures) {
      if (option.id == unitId) {
        unitName = option.name;
        break;
      }
    }

    Navigator.pop(
      context,
      SalesOrderLineItem(
        name: itemName,
        quantity: qty,
        unitPrice: price,
        unit: unitName,
        itemId: itemId,
        unitMeasureId: unitId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.addItem,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                SalesDropdownField<String>(
                  label: l10n.lineItems,
                  value: _itemId,
                  hint: l10n.addItem,
                  items: [
                    for (final item in widget.items)
                      DropdownMenuItem(
                        value: item.id,
                        child: Text(item.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (value) => setState(() => _itemId = value),
                ),
                const SizedBox(height: 12),
                SalesDropdownField<String>(
                  label: l10n.unit,
                  value: _unitMeasureId,
                  items: [
                    for (final unit in widget.unitMeasures)
                      DropdownMenuItem(
                        value: unit.id,
                        child: Text(unit.name),
                      ),
                  ],
                  onChanged: (value) => setState(() => _unitMeasureId = value),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.quantity),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: '${l10n.unitPrice} (${widget.currencyLabel})',
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                        ),
                        child: Text(l10n.save),
                      ),
                    ),
                  ],
                ),
                Text(
                  '',
                  style: TextStyle(color: scheme.onSurface, fontSize: 0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
