import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class ReturnableDeliveryItem extends Equatable {
  const ReturnableDeliveryItem({
    required this.deliveryItemId,
    required this.itemId,
    required this.itemDisplayName,
    required this.maxReturnableQuantity,
    required this.unitPrice,
    this.deliveredQuantity = 0,
    this.alreadyReturnedQuantity = 0,
    this.unitMeasureName = '',
  });

  final String deliveryItemId;
  final String itemId;
  final String itemDisplayName;
  final double deliveredQuantity;
  final double alreadyReturnedQuantity;
  final double maxReturnableQuantity;
  final double unitPrice;
  final String unitMeasureName;

  factory ReturnableDeliveryItem.fromJson(Map<String, dynamic> json) {
    return ReturnableDeliveryItem(
      deliveryItemId: jsonText(jsonAt(json, 'DeliveryItemId')),
      itemId: jsonText(jsonAt(json, 'ItemId')),
      itemDisplayName: jsonText(jsonAt(json, 'ItemDisplayName')),
      deliveredQuantity: jsonNumber(jsonAt(json, 'DeliveredQuantity')),
      alreadyReturnedQuantity: jsonNumber(
        jsonAt(json, 'AlreadyReturnedQuantity'),
      ),
      maxReturnableQuantity: jsonNumber(jsonAt(json, 'MaxReturnableQuantity')),
      unitPrice: jsonNumber(jsonAt(json, 'UnitPrice')),
      unitMeasureName: jsonText(jsonAt(json, 'UnitMeasureName')),
    );
  }

  @override
  List<Object?> get props => [
        deliveryItemId,
        itemId,
        itemDisplayName,
        deliveredQuantity,
        alreadyReturnedQuantity,
        maxReturnableQuantity,
        unitPrice,
        unitMeasureName,
      ];
}
