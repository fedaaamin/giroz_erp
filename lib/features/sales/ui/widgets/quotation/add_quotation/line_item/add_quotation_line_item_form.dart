import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_prices.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_items_page.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_actions.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_extra_fields.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_fields.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_title.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/catalog_item/quotation_catalog_item_dropdown.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/catalog_item/quotation_catalog_item_dropdown_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddQuotationLineItemForm extends StatelessWidget {
  const AddQuotationLineItemForm({
    super.key,
    required this.catalogItems,
    required this.customerId,
    required this.pageNumber,
    required this.hasNextPage,
    required this.selectedItemId,
    required this.valueLabel,
    required this.loadItems,
    required this.onCatalogSelected,
    required this.prices,
    required this.currencyLabel,
    required this.unitMeasureId,
    required this.onUnitChanged,
    required this.quantityController,
    this.quantityChangedFrom,
    this.quantityChangedTo,
    required this.onQuantityEditingComplete,
    required this.priceKey,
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
    required this.dimensionsController,
    required this.additionalInfoController,
    required this.onCancel,
    required this.onSave,
    this.catalogItem,
  });

  final List<QuotationCatalogItem> catalogItems;
  final String customerId;
  final int pageNumber;
  final bool hasNextPage;
  final String? selectedItemId;
  final String? valueLabel;
  final Future<QuotationItemsPage> Function({
    required String customerId,
    required int pageNumber,
    int pageSize,
    String? searchTerm,
  })?
  loadItems;
  final ValueChanged<QuotationCatalogItemDropdownResult> onCatalogSelected;
  final QuotationItemPrices? prices;
  final String currencyLabel;
  final String? unitMeasureId;
  final ValueChanged<String?> onUnitChanged;
  final TextEditingController quantityController;
  final String? quantityChangedFrom;
  final String? quantityChangedTo;
  final VoidCallback onQuantityEditingComplete;
  final String? priceKey;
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
  final TextEditingController dimensionsController;
  final TextEditingController additionalInfoController;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final QuotationCatalogItem? catalogItem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final itemId = selectedItemId;
    final itemPrices = prices;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AddQuotationLineItemTitle(title: l10n.addItem),
        const SizedBox(height: 16),
        QuotationCatalogItemDropdown(
          label: l10n.lineItems,
          hint: l10n.addItem,
          catalogItems: catalogItems,
          customerId: customerId,
          pageNumber: pageNumber,
          hasNextPage: hasNextPage,
          selectedItemId: itemId,
          valueLabel: valueLabel,
          loadItems: loadItems,
          onSelected: onCatalogSelected,
        ),
        if (itemId != null && itemPrices != null)
          AddQuotationLineItemFields(
            itemId: itemId,
            currencyLabel: currencyLabel,
            units: itemPrices.unitsForSales,
            unitMeasureId: unitMeasureId,
            onUnitChanged: onUnitChanged,
            quantityController: quantityController,
            quantityChangedFrom: quantityChangedFrom,
            quantityChangedTo: quantityChangedTo,
            minSalesLimit: itemPrices.minSalesLimit,
            maxSalesLimit: itemPrices.maxSalesLimit,
            onQuantityEditingComplete: onQuantityEditingComplete,
            priceKey: priceKey,
            priceOptions: itemPrices.priceOptions,
            customPriceKey: customPriceKey,
            onPriceKeyChanged: onPriceKeyChanged,
            customPriceController: customPriceController,
            discountValueController: discountValueController,
            onDiscountValueChanged: onDiscountValueChanged,
            discountPercentController: discountPercentController,
            onDiscountPercentChanged: onDiscountPercentChanged,
            taxes: taxes,
            taxId: taxId,
            onTaxChanged: onTaxChanged,
            isTaxLocked: isTaxLocked,
            catalogItem: catalogItem,
          ),
        if (itemId != null)
          AddQuotationLineItemExtraFields(
            dimensionsController: dimensionsController,
            additionalInfoController: additionalInfoController,
          ),
        const SizedBox(height: 20),
        AddQuotationLineItemActions(
          cancelLabel: l10n.cancel,
          saveLabel: l10n.save,
          onCancel: onCancel,
          onSave: onSave,
        ),
      ],
    );
  }
}
