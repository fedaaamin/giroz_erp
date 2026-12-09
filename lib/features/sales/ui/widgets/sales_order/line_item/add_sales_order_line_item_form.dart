import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_unit_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/line_item/category_unit_equivalent_hint.dart';
import 'package:giroz_erp/features/sales/ui/widgets/line_item/quantity_changed_hint.dart';
import 'package:giroz_erp/features/sales/ui/widgets/line_item/quantity_sales_limit_field.dart';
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
    required this.discountCtrl,
    required this.dimensionsCtrl,
    required this.additionalInfoCtrl,
    required this.unitMeasureId,
    required this.units,
    required this.currency,
    this.catalogItem,
    this.quantityChangedFrom,
    this.quantityChangedTo,
    required this.subtotal,
    required this.discountAmount,
    required this.total,
    required this.onUnit,
    required this.onChanged,
    required this.onQuantityEditingComplete,
  });

  final TextEditingController nameCtrl;
  final TextEditingController skuCtrl;
  final TextEditingController descCtrl;
  final TextEditingController qtyCtrl;
  final TextEditingController priceCtrl;
  final TextEditingController discountCtrl;
  final TextEditingController dimensionsCtrl;
  final TextEditingController additionalInfoCtrl;
  final String? unitMeasureId;
  final List<QuotationItemUnitOption> units;
  final QuotationCatalogItem? catalogItem;
  final String? quantityChangedFrom;
  final String? quantityChangedTo;
  final String currency;
  final double subtotal;
  final double discountAmount;
  final double total;
  final ValueChanged<String?> onUnit;
  final VoidCallback onChanged;
  final VoidCallback onQuantityEditingComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final modules = context.watch<CompanyConfigCubit>().state.modules;
    final allowItemDiscount = modules.salesOrderPerItemDiscount;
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
        CategoryUnitEquivalentHint(
          quantityController: qtyCtrl,
          hasCategoryBinding: catalogItem?.hasCategoryBinding ?? false,
          selectedUnitId: unitMeasureId ?? '',
          selectedRefRatio: _orderUnitRefRatio(units, unitMeasureId),
          selectedIsSmaller: _orderUnitIsSmaller(units, unitMeasureId),
          categoryUnitMeasureId: catalogItem?.categoryUnitMeasureId ?? '',
          categoryUnitMeasureName: catalogItem?.categoryUnitMeasureName ?? '',
          isCategoryUnitDiscrete: catalogItem?.isCategoryUnitDiscrete ?? false,
        ),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LineItemFieldLabel(l10n.quantity),
                  QuantitySalesLimitField(
                    controller: qtyCtrl,
                    useLineItemDecoration: true,
                    minSalesLimit: catalogItem?.minSalesLimit,
                    maxSalesLimit: catalogItem?.maxSalesLimit,
                    onChanged: (_) => onChanged(),
                    onEditingComplete: onQuantityEditingComplete,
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
                    key: ValueKey('${unitMeasureId ?? ''}_${units.length}'),
                    initialValue: _orderDropdownValue(units, unitMeasureId),
                    isExpanded: true,
                    decoration: lineItemInputDeco(context),
                    items: [
                      for (final unit in units)
                        DropdownMenuItem(
                          value: unit.id,
                          child: Text(unit.name),
                        ),
                    ],
                    onChanged: units.isEmpty ? null : onUnit,
                  ),
                ],
              ),
            ),
          ],
        ),
        QuantityChangedHint(
          fromQuantity: quantityChangedFrom,
          toQuantity: quantityChangedTo,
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
            if (allowItemDiscount) ...[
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
        if (modules.itemDimensions) ...[
          const SizedBox(height: 12),
          LineItemFieldLabel(l10n.dimensions),
          TextField(
            controller: dimensionsCtrl,
            textInputAction: TextInputAction.next,
            decoration: lineItemInputDeco(context, hint: l10n.dimensions),
          ),
        ],
        if (modules.hasAdditionalColumn) ...[
          const SizedBox(height: 12),
          LineItemFieldLabel(l10n.additionalInfo),
          TextField(
            controller: additionalInfoCtrl,
            maxLines: 2,
            decoration: lineItemInputDeco(context, hint: l10n.additionalInfo),
          ),
        ],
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
              if (allowItemDiscount) ...[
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

String? _orderDropdownValue(
  List<QuotationItemUnitOption> units,
  String? unitMeasureId,
) {
  for (final unit in units) {
    if (unit.id == unitMeasureId) return unit.id;
  }
  return null;
}

double _orderUnitRefRatio(
  List<QuotationItemUnitOption> units,
  String? unitMeasureId,
) {
  for (final unit in units) {
    if (unit.id == unitMeasureId) return unit.refRatio;
  }
  return 1;
}

bool _orderUnitIsSmaller(
  List<QuotationItemUnitOption> units,
  String? unitMeasureId,
) {
  for (final unit in units) {
    if (unit.id == unitMeasureId) return unit.isSmaller;
  }
  return false;
}
