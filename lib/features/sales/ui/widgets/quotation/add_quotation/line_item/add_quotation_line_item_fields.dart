import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_price_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_unit_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_custom_price_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_discount_fields.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_price_dropdown.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_quantity_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_tax_dropdown.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_unit_dropdown.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddQuotationLineItemFields extends StatelessWidget {
  const AddQuotationLineItemFields({
    super.key,
    required this.itemId,
    required this.currencyLabel,
    required this.units,
    required this.unitMeasureId,
    required this.onUnitChanged,
    required this.quantityController,
    required this.onQuantityEditingComplete,
    required this.priceKey,
    required this.priceOptions,
    required this.customPriceKey,
    required this.onPriceKeyChanged,
    required this.customPriceController,
    required this.discountValueController,
    required this.onDiscountValueChanged,
    required this.discountPercentController,
    required this.onDiscountPercentChanged,
    required this.taxes,
    required this.taxId,
    required this.onTaxChanged,
  });

  final String itemId;
  final String currencyLabel;
  final List<QuotationItemUnitOption> units;
  final String? unitMeasureId;
  final ValueChanged<String?> onUnitChanged;
  final TextEditingController quantityController;
  final VoidCallback onQuantityEditingComplete;
  final String? priceKey;
  final List<QuotationItemPriceOption> priceOptions;
  final String customPriceKey;
  final ValueChanged<String?> onPriceKeyChanged;
  final TextEditingController customPriceController;
  final TextEditingController discountValueController;
  final ValueChanged<String> onDiscountValueChanged;
  final TextEditingController discountPercentController;
  final ValueChanged<String> onDiscountPercentChanged;
  final List<QuotationLookupOption> taxes;
  final String? taxId;
  final ValueChanged<String?> onTaxChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final showCustomPrice = priceKey == customPriceKey;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        AddQuotationLineItemUnitDropdown(
          itemId: itemId,
          label: l10n.unit,
          units: units,
          unitMeasureId: unitMeasureId,
          onChanged: onUnitChanged,
        ),
        const SizedBox(height: 12),
        AddQuotationLineItemQuantityField(
          label: l10n.quantity,
          controller: quantityController,
          onEditingComplete: onQuantityEditingComplete,
        ),
        const SizedBox(height: 12),
        AddQuotationLineItemPriceDropdown(
          itemId: itemId,
          label: '${l10n.unitPrice} ($currencyLabel)',
          hint: l10n.unitPrice,
          priceKey: priceKey,
          priceOptions: priceOptions,
          customPriceKey: customPriceKey,
          customPriceLabel: l10n.customize,
          onChanged: onPriceKeyChanged,
        ),
        if (showCustomPrice) ...[
          const SizedBox(height: 12),
          AddQuotationLineItemCustomPriceField(
            label: '${l10n.unitPrice} ',
            controller: customPriceController,
          ),
        ],
        const SizedBox(height: 12),
        AddQuotationLineItemDiscountFields(
          valueLabel: '${l10n.discountValue} ($currencyLabel)',
          percentLabel: l10n.discountPercent,
          valueController: discountValueController,
          percentController: discountPercentController,
          onValueChanged: onDiscountValueChanged,
          onPercentChanged: onDiscountPercentChanged,
        ),
        const SizedBox(height: 12),
        AddQuotationLineItemTaxDropdown(
          label: l10n.taxes,
          taxes: taxes,
          taxId: taxId,
          onChanged: onTaxChanged,
        ),
      ],
    );
  }
}
