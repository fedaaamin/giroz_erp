import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class QuotationPricePermissions extends Equatable {
  const QuotationPricePermissions({
    this.canSeeUnitPrice = false,
    this.canSeeCostPrice = false,
    this.canSeeAveragePrice = false,
    this.canSeeSectoralPrice = false,
    this.canSeeLastBuyingPrice = false,
    this.canSeePriceListPrice = false,
    this.canSeeCustomPrice = false,
  });

  final bool canSeeUnitPrice;
  final bool canSeeCostPrice;
  final bool canSeeAveragePrice;
  final bool canSeeSectoralPrice;
  final bool canSeeLastBuyingPrice;
  final bool canSeePriceListPrice;
  final bool canSeeCustomPrice;

  factory QuotationPricePermissions.fromJson(Map<String, dynamic> json) {
    return QuotationPricePermissions(
      canSeeUnitPrice: jsonFlag(jsonAt(json, 'CanSeeUnitPrice')),
      canSeeCostPrice: jsonFlag(jsonAt(json, 'CanSeeCostPrice')),
      canSeeAveragePrice: jsonFlag(jsonAt(json, 'CanSeeAveragePrice')),
      canSeeSectoralPrice: jsonFlag(jsonAt(json, 'CanSeeSectoralPrice')),
      canSeeLastBuyingPrice: jsonFlag(jsonAt(json, 'CanSeeLastBuyingPrice')),
      canSeePriceListPrice: jsonFlag(jsonAt(json, 'CanSeePriceListPrice')),
      canSeeCustomPrice: jsonFlag(jsonAt(json, 'CanSeeCustomPrice')),
    );
  }

  @override
  List<Object?> get props => [
    canSeeUnitPrice,
    canSeeCostPrice,
    canSeeAveragePrice,
    canSeeSectoralPrice,
    canSeeLastBuyingPrice,
    canSeePriceListPrice,
    canSeeCustomPrice,
  ];
}
