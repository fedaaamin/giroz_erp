import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/line_item/line_item_field_label.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/line_item/line_item_input_deco.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/line_item/line_item_total_row.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class AddSalesOrderLineItemForm extends StatelessWidget {
  const AddSalesOrderLineItemForm({
    super.key,
    required this.nameCtrl,
    required this.skuCtrl,
    required this.descCtrl,
    required this.qtyCtrl,
    required this.priceCtrl,
    this.showDiscount = true,
    required this.discountCtrl,
    required this.unit,
    required this.units,
    required this.currency,
    required this.subtotal,
    required this.discountAmount,
    required this.total,
    required this.onUnit,
    required this.onChanged,
  });

  final TextEditingController nameCtrl;
  final TextEditingController skuCtrl;
  final TextEditingController descCtrl;
  final TextEditingController qtyCtrl;
  final TextEditingController priceCtrl;
  final bool showDiscount;
  final TextEditingController discountCtrl;
  final String unit;
  final List<String> units;
  final String currency;
  final double subtotal;
  final double discountAmount;
  final double total;
  final ValueChanged<String> onUnit;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final money = NumberFormat('#,##0.00');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LineItemFieldLabel(l10n.itemName),
        TextField(
          controller: nameCtrl,
          textInputAction: TextInputAction.next,
          decoration: lineItemInputDeco(context, hint: l10n.itemNameHint),
        ),
        const SizedBox(height: 12),
        LineItemFieldLabel(l10n.itemSku),
        TextField(
          controller: skuCtrl,
          textInputAction: TextInputAction.next,
          decoration: lineItemInputDeco(context, hint: l10n.itemSkuHint),
        ),
        const SizedBox(height: 12),
        LineItemFieldLabel(l10n.itemDescription),
        TextField(
          controller: descCtrl,
          maxLines: 3,
          decoration: lineItemInputDeco(
            context,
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
                  LineItemFieldLabel(l10n.quantity),
                  TextField(
                    controller: qtyCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => onChanged(),
                    decoration: lineItemInputDeco(context),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LineItemFieldLabel(l10n.unit),
                  DropdownButtonFormField<String>(
                    initialValue: unit,
                    isExpanded: true,
                    decoration: lineItemInputDeco(context),
                    items: units
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) onUnit(v);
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
                  LineItemFieldLabel(l10n.unitPrice),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    onChanged: (_) => onChanged(),
                    decoration: lineItemInputDeco(
                      context,
                      hint: '0.00',
                      suffix: currency,
                    ),
                  ),
                ],
              ),
            ),
            if (showDiscount) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LineItemFieldLabel(l10n.discountPercent),
                    TextField(
                      controller: discountCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => onChanged(),
                      decoration: lineItemInputDeco(
                        context,
                        hint: '0',
                        suffix: '%',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark
                ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
                : const Color(0xFFF1F5FB),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              LineItemTotalRow(
                label: l10n.subtotal,
                value: '${money.format(subtotal)} $currency',
              ),
              if (showDiscount) ...[
                const SizedBox(height: 6),
                LineItemTotalRow(
                  label: l10n.discount,
                  value: '- ${money.format(discountAmount)} $currency',
                ),
              ],
              const Divider(height: 18),
              LineItemTotalRow(
                label: l10n.lineTotal,
                value: '${money.format(total)} $currency',
                emphasize: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
