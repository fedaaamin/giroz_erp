import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_item_prices.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_price_permissions.dart';

/// One catalog row from `GET /api/sales/quotations/items`.
class QuotationCatalogItem extends Equatable {
  const QuotationCatalogItem({
    required this.itemId,
    required this.displayName,
    required this.itemNumber,
    required this.defaultPrice,
    required this.unitMeasureId,
    required this.unitMeasureName,
    required this.itemUoms,
    required this.permissions,
    this.taxId = '',
    this.taxPercentage = 0,
    this.minSalesLimit,
    this.maxSalesLimit,
    this.isUnitUom = true,
    this.dimensionsText = '',
    this.priceListPrice = 0,
    this.costPrice = 0,
    this.sectoralPrice = 0,
    this.lastBuyingPrice = 0,
    this.averagePrice = 0,
  });

  final String itemId;
  final String displayName;
  final String itemNumber;
  final double defaultPrice;
  final String unitMeasureId;
  final String unitMeasureName;
  final String taxId;
  final double taxPercentage;
  final double? minSalesLimit;
  final double? maxSalesLimit;
  final bool isUnitUom;
  final List<QuotationLookupOption> itemUoms;
  final String dimensionsText;
  final double priceListPrice;
  final double costPrice;
  final double sectoralPrice;
  final double lastBuyingPrice;
  final double averagePrice;
  final QuotationPricePermissions permissions;

  String get dropdownLabel {
    if (itemNumber.trim().isEmpty) return displayName;
    return '$displayName ($itemNumber)';
  }

  QuotationItemPrices toItemPrices() {
    return QuotationItemPrices(
      priceOptions: visiblePriceOptions(),
      unitsForSales: [
        for (final unit in itemUoms)
          QuotationItemUnitOption(
            id: unit.id,
            name: unit.name,
            selected: unit.id == unitMeasureId,
          ),
      ],
      minSalesLimit: minSalesLimit,
      maxSalesLimit: maxSalesLimit,
    );
  }

  List<QuotationItemPriceOption> visiblePriceOptions() {
    final entries = <(String, bool, String, double)>[
      ('UnitPrice', permissions.canSeeUnitPrice, 'Unit Price', defaultPrice),
      ('CostPrice', permissions.canSeeCostPrice, 'Cost Price', costPrice),
      (
        'SectoralPrice',
        permissions.canSeeSectoralPrice,
        'Sectoral Price',
        sectoralPrice,
      ),
      (
        'LastBuyingPrice',
        permissions.canSeeLastBuyingPrice,
        'Last Buying Price',
        lastBuyingPrice,
      ),
      (
        'AveragePrice',
        permissions.canSeeAveragePrice,
        'Average Price',
        averagePrice,
      ),
      (
        'PriceListPrice',
        permissions.canSeePriceListPrice,
        'Price List Price',
        priceListPrice,
      ),
    ];
    return [
      for (final entry in entries)
        if (entry.$2)
          QuotationItemPriceOption(
            key: entry.$1,
            label: entry.$3,
            amount: entry.$4,
          ),
    ];
  }

  factory QuotationCatalogItem.fromJson(Map<String, dynamic> json) {
    return QuotationCatalogItem(
      itemId: jsonText(jsonAt(json, 'ItemId')),
      displayName: jsonText(jsonAt(json, 'DisplayName')),
      itemNumber: jsonText(jsonAt(json, 'ItemNumber')),
      defaultPrice: jsonNumber(jsonAt(json, 'DefaultPrice')),
      unitMeasureId: jsonText(jsonAt(json, 'UnitMeasureId')),
      unitMeasureName: jsonText(jsonAt(json, 'UnitMeasureName')),
      taxId: _catalogTaxId(json),
      taxPercentage: parseTaxPercentage(json),
      minSalesLimit: _nullableNumber(jsonAt(json, 'MinSalesLimit')),
      maxSalesLimit: _nullableNumber(jsonAt(json, 'MaxSalesLimit')),
      isUnitUom: jsonFlag(jsonAt(json, 'IsUnitUOM')),
      itemUoms: [
        for (final row in jsonMaps(jsonAt(json, 'ItemUOMs')))
          QuotationLookupOption.fromJson(row),
      ],
      dimensionsText: jsonText(jsonAt(json, 'DimensionsText')),
      priceListPrice: jsonNumber(jsonAt(json, 'PriceListPrice')),
      costPrice: jsonNumber(jsonAt(json, 'CostPrice')),
      sectoralPrice: jsonNumber(jsonAt(json, 'SectoralPrice')),
      lastBuyingPrice: jsonNumber(jsonAt(json, 'LastBuyingPrice')),
      averagePrice: jsonNumber(jsonAt(json, 'AveragePrice')),
      permissions: QuotationPricePermissions.fromJson(
        jsonMap(jsonAt(json, 'Permissions')) ?? const {},
      ),
    );
  }

  @override
  List<Object?> get props => [
        itemId,
        displayName,
        itemNumber,
        defaultPrice,
        unitMeasureId,
        unitMeasureName,
        taxId,
        taxPercentage,
        minSalesLimit,
        maxSalesLimit,
        isUnitUom,
        itemUoms,
        dimensionsText,
        priceListPrice,
        costPrice,
        sectoralPrice,
        lastBuyingPrice,
        averagePrice,
        permissions,
      ];
}

String _catalogTaxId(Map<String, dynamic> json) {
  final direct = jsonText(jsonAt(json, 'TaxId'));
  if (direct.isNotEmpty) return direct;
  final tax = jsonMap(jsonAt(json, 'Tax'));
  if (tax == null) return '';
  return jsonText(jsonAt(tax, 'Id'));
}

/// Paginated page from `GET /api/sales/quotations/items`.
class QuotationItemsPage extends Equatable {
  const QuotationItemsPage({
    required this.items,
    required this.pageNumber,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  final List<QuotationCatalogItem> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasPreviousPage;
  final bool hasNextPage;

  factory QuotationItemsPage.fromJson(Map<String, dynamic> json) {
    return QuotationItemsPage(
      items: [
        for (final row in jsonMaps(jsonAt(json, 'Items')))
          QuotationCatalogItem.fromJson(row),
      ],
      pageNumber: jsonNumber(jsonAt(json, 'PageNumber')).toInt(),
      pageSize: jsonNumber(jsonAt(json, 'PageSize')).toInt(),
      totalCount: jsonNumber(jsonAt(json, 'TotalCount')).toInt(),
      totalPages: jsonNumber(jsonAt(json, 'TotalPages')).toInt(),
      hasPreviousPage: jsonFlag(jsonAt(json, 'HasPreviousPage')),
      hasNextPage: jsonFlag(jsonAt(json, 'HasNextPage')),
    );
  }

  @override
  List<Object?> get props => [
        items,
        pageNumber,
        pageSize,
        totalCount,
        totalPages,
        hasPreviousPage,
        hasNextPage,
      ];
}

double? _nullableNumber(Object? raw) {
  if (raw == null) return null;
  if (raw is num) return raw.toDouble();
  return double.tryParse(raw.toString().trim());
}
