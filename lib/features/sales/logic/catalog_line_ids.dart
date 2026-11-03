import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';

/// Fills empty tax and unit ids from the catalog.
///
/// Quotation keeps a saved line's tax and uses the longer unit fallback.
/// A sales order takes the catalog tax first and a shorter unit match.
List<SalesOrderLineItem> fillCatalogLineIds({
  required List<SalesOrderLineItem> items,
  required List<QuotationCatalogItem> catalogItems,
  required List<QuotationLookupOption> taxes,
  required bool quotationRules,
  String defaultTaxId = '',
  bool isTaxLocked = false,
}) {
  final lockedItems = _withLockedTax(
    items,
    defaultTaxId: defaultTaxId,
    isTaxLocked: isTaxLocked,
  );
  if (lockedItems.isEmpty || catalogItems.isEmpty) {
    return List<SalesOrderLineItem>.from(lockedItems);
  }
  return [
    for (final item in lockedItems)
      _filledLine(
        item: item,
        catalogItems: catalogItems,
        taxes: taxes,
        quotationRules: quotationRules,
      ),
  ];
}

List<SalesOrderLineItem> _withLockedTax(
  List<SalesOrderLineItem> items, {
  required String defaultTaxId,
  required bool isTaxLocked,
}) {
  if (!isTaxLocked) return items;
  final lockedId = defaultTaxId.trim();
  if (lockedId.isEmpty) return items;
  return [
    for (final item in items)
      item.taxId == lockedId ? item : item.copyWith(taxId: lockedId),
  ];
}

SalesOrderLineItem _filledLine({
  required SalesOrderLineItem item,
  required List<QuotationCatalogItem> catalogItems,
  required List<QuotationLookupOption> taxes,
  required bool quotationRules,
}) {
  if (quotationRules && item.itemId.trim().isEmpty) return item;
  final catalog = _catalogFor(catalogItems, item.itemId);
  if (catalog == null) return item;
  if (quotationRules) return _quotationLine(item, catalog, taxes);
  return _orderLine(item, catalog, taxes);
}

QuotationCatalogItem? _catalogFor(
  List<QuotationCatalogItem> catalogItems,
  String itemId,
) {
  for (final row in catalogItems) {
    if (row.itemId == itemId) return row;
  }
  return null;
}

SalesOrderLineItem _quotationLine(
  SalesOrderLineItem item,
  QuotationCatalogItem catalog,
  List<QuotationLookupOption> taxes,
) {
  final needsUnit = item.unitMeasureId.trim().isEmpty;
  final needsTax = item.taxId.trim().isEmpty;
  final filled = !needsUnit && !needsTax
      ? item
      : item.copyWith(
          unitMeasureId: needsUnit
              ? _quotationUnitId(item, catalog)
              : item.unitMeasureId,
          taxId: _quotationTaxId(item, catalog, taxes),
        );
  return _withCatalogBinding(filled, catalog);
}

SalesOrderLineItem _orderLine(
  SalesOrderLineItem item,
  QuotationCatalogItem catalog,
  List<QuotationLookupOption> taxes,
) {
  final taxId = _orderTaxId(item, catalog, taxes);
  final unitId = item.unitMeasureId.trim().isNotEmpty
      ? item.unitMeasureId
      : _orderUnitId(item, catalog);
  final filled = taxId == item.taxId && unitId == item.unitMeasureId
      ? item
      : item.copyWith(taxId: taxId, unitMeasureId: unitId);
  return _withCatalogBinding(filled, catalog);
}

SalesOrderLineItem _withCatalogBinding(
  SalesOrderLineItem item,
  QuotationCatalogItem catalog,
) {
  final unitId = item.enteredUnitMeasureId.trim().isNotEmpty
      ? item.enteredUnitMeasureId
      : item.unitMeasureId;
  return item.copyWith(
    hasCategoryBinding: catalog.hasCategoryBinding,
    isUnitUom: catalog.isUnitUom,
    categoryUnitMeasureId: catalog.categoryUnitMeasureId,
    categoryUnitMeasureName: catalog.categoryUnitMeasureName,
    categoryRefRatio: catalog.categoryRefRatio,
    selectedUnitRefRatio: _refRatioFor(catalog, unitId),
  );
}

double _refRatioFor(QuotationCatalogItem catalog, String unitId) {
  for (final unit in catalog.itemUoms) {
    if (unit.id == unitId) return unit.refRatio;
  }
  return 1;
}

String _quotationTaxId(
  SalesOrderLineItem item,
  QuotationCatalogItem catalog,
  List<QuotationLookupOption> taxes,
) {
  final saved = item.taxId.trim();
  if (saved.isNotEmpty) return saved;
  if (item.id.trim().isNotEmpty) {
    return _rateTaxId(taxes, item, fallback: item.taxId);
  }
  if (catalog.taxId.trim().isNotEmpty) return catalog.taxId;
  return item.taxId;
}

String _orderTaxId(
  SalesOrderLineItem item,
  QuotationCatalogItem catalog,
  List<QuotationLookupOption> taxes,
) {
  if (item.taxId.trim().isNotEmpty) return item.taxId;
  if (catalog.taxId.trim().isNotEmpty) return catalog.taxId;
  return _rateTaxId(taxes, item, fallback: '');
}

String _rateTaxId(
  List<QuotationLookupOption> taxes,
  SalesOrderLineItem item, {
  required String fallback,
}) {
  if (item.taxPercentage == 0 && item.deductionPercentage == 0) {
    return fallback;
  }
  for (final tax in taxes) {
    if (tax.id.trim().isEmpty) continue;
    final sameRate = (tax.percentage - item.taxPercentage).abs() < 0.001;
    final sameDeduction =
        (tax.deductionPercentage - item.deductionPercentage).abs() < 0.001;
    if (sameRate && sameDeduction) return tax.id;
  }
  return fallback;
}

String _quotationUnitId(SalesOrderLineItem item, QuotationCatalogItem catalog) {
  final unitName = item.unit.trim().toLowerCase();
  if (unitName.isNotEmpty) {
    for (final unit in catalog.itemUoms) {
      if (unit.name.trim().toLowerCase() == unitName) return unit.id;
    }
    if (catalog.unitMeasureName.trim().toLowerCase() == unitName) {
      return catalog.unitMeasureId;
    }
  }
  if (catalog.unitMeasureId.trim().isNotEmpty) return catalog.unitMeasureId;
  if (catalog.itemUoms.isNotEmpty) return catalog.itemUoms.first.id;
  return '';
}

String _orderUnitId(SalesOrderLineItem item, QuotationCatalogItem catalog) {
  final unitName = item.unit.trim().toLowerCase();
  for (final unit in catalog.itemUoms) {
    if (unit.id.trim().isEmpty) continue;
    if (unit.name.trim().toLowerCase() == unitName) return unit.id;
  }
  return catalog.unitMeasureId;
}
