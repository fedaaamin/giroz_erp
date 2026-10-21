import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_unit_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_price_option.dart';

/// Prices + UOMs derived from a catalog item (no separate prices API).
class QuotationItemPrices extends Equatable {
  const QuotationItemPrices({
    required this.priceOptions,
    required this.unitsForSales,
    this.minSalesLimit,
    this.maxSalesLimit,
  });

  final List<QuotationItemPriceOption> priceOptions;
  final List<QuotationItemUnitOption> unitsForSales;
  final double? minSalesLimit;
  final double? maxSalesLimit;

  String? get defaultUnitId {
    for (final unit in unitsForSales) {
      if (unit.selected) return unit.id;
    }
    if (unitsForSales.isEmpty) return null;
    return unitsForSales.first.id;
  }

  @override
  List<Object?> get props => [
        priceOptions,
        unitsForSales,
        minSalesLimit,
        maxSalesLimit,
      ];
}
