import 'package:equatable/equatable.dart';

/// One UOM option for a quotation line item.
class QuotationItemUnitOption extends Equatable {
  const QuotationItemUnitOption({
    required this.id,
    required this.name,
    this.selected = false,
  });

  final String id;
  final String name;
  final bool selected;

  @override
  List<Object?> get props => [id, name, selected];
}

/// One visible price option for a quotation line item.
class QuotationItemPriceOption extends Equatable {
  const QuotationItemPriceOption({
    required this.key,
    required this.label,
    required this.amount,
  });

  final String key;
  final String label;
  final double amount;

  @override
  List<Object?> get props => [key, label, amount];
}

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
