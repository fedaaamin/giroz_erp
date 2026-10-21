import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class DeliverableOrderItem extends Equatable {
  const DeliverableOrderItem({
    required this.salesOrderItemId,
    required this.itemId,
    required this.itemDisplayName,
    required this.itemNumber,
    required this.orderedQuantity,
    required this.deliveredQuantity,
    required this.remainingQuantity,
    required this.unitMeasureName,
    this.unitMeasureId = '',
  });

  final String salesOrderItemId;
  final String itemId;
  final String itemDisplayName;
  final String itemNumber;
  final double orderedQuantity;
  final double deliveredQuantity;
  final double remainingQuantity;
  final String unitMeasureName;
  final String unitMeasureId;

  String get title {
    if (itemDisplayName.trim().isNotEmpty) return itemDisplayName;
    return itemNumber;
  }

  factory DeliverableOrderItem.fromJson(Map<String, dynamic> json) {
    return DeliverableOrderItem(
      salesOrderItemId: jsonText(jsonAt(json, 'SalesOrderItemId')),
      itemId: jsonText(jsonAt(json, 'ItemId')),
      itemDisplayName: jsonText(jsonAt(json, 'ItemDisplayName')),
      itemNumber: jsonText(jsonAt(json, 'ItemNumber')),
      orderedQuantity: jsonNumber(jsonAt(json, 'OrderedQuantity')),
      deliveredQuantity: jsonNumber(jsonAt(json, 'DeliveredQuantity')),
      remainingQuantity: jsonNumber(jsonAt(json, 'RemainingQuantity')),
      unitMeasureName: jsonText(jsonAt(json, 'UnitMeasureName')),
      unitMeasureId: jsonText(jsonAt(json, 'UnitMeasureId')),
    );
  }

  @override
  List<Object?> get props => [
        salesOrderItemId,
        itemId,
        itemDisplayName,
        itemNumber,
        orderedQuantity,
        deliveredQuantity,
        remainingQuantity,
        unitMeasureName,
        unitMeasureId,
      ];
}
