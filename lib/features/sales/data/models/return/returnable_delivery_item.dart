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
    this.unitMeasureId = '',
    double? enteredQuantity,
    String? enteredUnitMeasureId,
    String? enteredUnitMeasureName,
  })  : enteredQuantity = enteredQuantity ?? deliveredQuantity,
        enteredUnitMeasureId = enteredUnitMeasureId ?? unitMeasureId,
        enteredUnitMeasureName = enteredUnitMeasureName ?? unitMeasureName;

  final String deliveryItemId;
  final String itemId;
  final String itemDisplayName;
  final double deliveredQuantity;
  final double alreadyReturnedQuantity;
  final double maxReturnableQuantity;
  final double unitPrice;
  final String unitMeasureName;
  final String unitMeasureId;
  final double enteredQuantity;
  final String enteredUnitMeasureId;
  final String enteredUnitMeasureName;

  factory ReturnableDeliveryItem.fromJson(Map<String, dynamic> json) {
    final deliveredQuantity = jsonNumber(jsonAt(json, 'DeliveredQuantity'));
    final unitMeasureId = jsonText(jsonAt(json, 'UnitMeasureId'));
    final unitMeasureName = jsonText(jsonAt(json, 'UnitMeasureName'));
    final enteredQuantityRaw = jsonAt(json, 'EnteredQuantity');
    final enteredUnitIdRaw = jsonAt(json, 'EnteredUnitMeasureId');
    final enteredUnitNameRaw = jsonAt(json, 'EnteredUnitMeasureName');
    return ReturnableDeliveryItem(
      deliveryItemId: jsonText(jsonAt(json, 'DeliveryItemId')),
      itemId: jsonText(jsonAt(json, 'ItemId')),
      itemDisplayName: jsonText(jsonAt(json, 'ItemDisplayName')),
      deliveredQuantity: deliveredQuantity,
      alreadyReturnedQuantity: jsonNumber(
        jsonAt(json, 'AlreadyReturnedQuantity'),
      ),
      maxReturnableQuantity: jsonNumber(jsonAt(json, 'MaxReturnableQuantity')),
      unitPrice: jsonNumber(jsonAt(json, 'UnitPrice')),
      unitMeasureName: unitMeasureName,
      unitMeasureId: unitMeasureId,
      enteredQuantity: enteredQuantityRaw == null
          ? deliveredQuantity
          : jsonNumber(enteredQuantityRaw),
      enteredUnitMeasureId: enteredUnitIdRaw == null
          ? unitMeasureId
          : jsonText(enteredUnitIdRaw),
      enteredUnitMeasureName: enteredUnitNameRaw == null
          ? unitMeasureName
          : jsonText(enteredUnitNameRaw),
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
        unitMeasureId,
        enteredQuantity,
        enteredUnitMeasureId,
        enteredUnitMeasureName,
      ];
}
