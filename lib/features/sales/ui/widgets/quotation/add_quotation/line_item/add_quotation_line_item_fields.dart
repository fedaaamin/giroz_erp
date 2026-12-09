import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_price_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_unit_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/line_item/category_unit_equivalent_hint.dart';
import 'package:giroz_erp/features/sales/ui/widgets/line_item/quantity_changed_hint.dart';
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
    this.quantityChangedFrom,
    this.quantityChangedTo,
    this.minSalesLimit,
    this.maxSalesLimit,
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
    this.isTaxLocked = false,
    this.catalogItem,
  });

  final String itemId;
  final String currencyLabel;
  final List<QuotationItemUnitOption> units;
  final String? unitMeasureId;
  final ValueChanged<String?> onUnitChanged;
  final TextEditingController quantityController;
  final String? quantityChangedFrom;
  final String? quantityChangedTo;
  final double? minSalesLimit;
  final double? maxSalesLimit;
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
  final bool isTaxLocked;
  final QuotationCatalogItem? catalogItem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final allowItemDiscount = context
        .watch<CompanyConfigCubit>()
        .state
        .modules
        .salesOrderPerItemDiscount;
    final allowCustomPrice =
        catalogItem?.permissions.canSeeCustomPrice ?? false;
    final showCustomPriceField =
        allowCustomPrice && priceKey == customPriceKey;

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
        CategoryUnitEquivalentHint(
          quantityController: quantityController,
          hasCategoryBinding: catalogItem?.hasCategoryBinding ?? false,
          selectedUnitId: unitMeasureId ?? '',
          selectedRefRatio: _selectedRefRatio(units, unitMeasureId),
          selectedIsSmaller: _selectedIsSmaller(units, unitMeasureId),
          categoryUnitMeasureId: catalogItem?.categoryUnitMeasureId ?? '',
          categoryUnitMeasureName: catalogItem?.categoryUnitMeasureName ?? '',
          isCategoryUnitDiscrete: catalogItem?.isCategoryUnitDiscrete ?? false,
        ),
        AddQuotationLineItemQuantityField(
          label: l10n.quantity,
          controller: quantityController,
          onEditingComplete: onQuantityEditingComplete,
          minSalesLimit: minSalesLimit,
          maxSalesLimit: maxSalesLimit,
        ),
        QuantityChangedHint(
          fromQuantity: quantityChangedFrom,
          toQuantity: quantityChangedTo,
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
          allowCustomPrice: allowCustomPrice,
          onChanged: onPriceKeyChanged,
        ),
        if (showCustomPriceField) ...[
          const SizedBox(height: 12),
          AddQuotationLineItemCustomPriceField(
            label: '${l10n.unitPrice} ',
            controller: customPriceController,
          ),
        ],
        if (allowItemDiscount) ...[
          const SizedBox(height: 12),
          AddQuotationLineItemDiscountFields(
            valueLabel: '${l10n.discountValue} ($currencyLabel)',
            percentLabel: l10n.discountPercent,
            valueController: discountValueController,
            percentController: discountPercentController,
            onValueChanged: onDiscountValueChanged,
            onPercentChanged: onDiscountPercentChanged,
          ),
        ],
        const SizedBox(height: 12),
        AddQuotationLineItemTaxDropdown(
          label: l10n.taxes,
          taxes: taxes,
          taxId: taxId,
          onChanged: onTaxChanged,
          isTaxLocked: isTaxLocked,
        ),
      ],
    );
  }
}

double _selectedRefRatio(
  List<QuotationItemUnitOption> units,
  String? unitMeasureId,
) {
  for (final unit in units) {
    if (unit.id == unitMeasureId) return unit.refRatio;
  }
  return 1;
}

bool _selectedIsSmaller(
  List<QuotationItemUnitOption> units,
  String? unitMeasureId,
) {
  for (final unit in units) {
    if (unit.id == unitMeasureId) return unit.isSmaller;
  }
  return false;
}
