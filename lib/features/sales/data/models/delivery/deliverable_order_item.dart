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
    double? enteredQuantity,
    String? enteredUnitMeasureId,
    String? enteredUnitMeasureName,
  })  : enteredQuantity = enteredQuantity ?? orderedQuantity,
        enteredUnitMeasureId = enteredUnitMeasureId ?? unitMeasureId,
        enteredUnitMeasureName = enteredUnitMeasureName ?? unitMeasureName;

  final String salesOrderItemId;
  final String itemId;
  final String itemDisplayName;
  final String itemNumber;
  final double orderedQuantity;
  final double deliveredQuantity;
  final double remainingQuantity;
  final String unitMeasureName;
  final String unitMeasureId;
  final double enteredQuantity;
  final String enteredUnitMeasureId;
  final String enteredUnitMeasureName;

  String get title {
    if (itemDisplayName.trim().isNotEmpty) return itemDisplayName;
    return itemNumber;
  }

  factory DeliverableOrderItem.fromJson(Map<String, dynamic> json) {
    final orderedQuantity = jsonNumber(jsonAt(json, 'OrderedQuantity'));
    final unitMeasureId = jsonText(jsonAt(json, 'UnitMeasureId'));
    final unitMeasureName = jsonText(jsonAt(json, 'UnitMeasureName'));
    final enteredQuantityRaw = jsonAt(json, 'EnteredQuantity');
    final enteredUnitIdRaw = jsonAt(json, 'EnteredUnitMeasureId');
    final enteredUnitNameRaw = jsonAt(json, 'EnteredUnitMeasureName');
    return DeliverableOrderItem(
      salesOrderItemId: jsonText(jsonAt(json, 'SalesOrderItemId')),
      itemId: jsonText(jsonAt(json, 'ItemId')),
      itemDisplayName: jsonText(jsonAt(json, 'ItemDisplayName')),
      itemNumber: jsonText(jsonAt(json, 'ItemNumber')),
      orderedQuantity: orderedQuantity,
      deliveredQuantity: jsonNumber(jsonAt(json, 'DeliveredQuantity')),
      remainingQuantity: jsonNumber(jsonAt(json, 'RemainingQuantity')),
      unitMeasureName: unitMeasureName,
      unitMeasureId: unitMeasureId,
      enteredQuantity: enteredQuantityRaw == null
          ? orderedQuantity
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
        salesOrderItemId,
        itemId,
        itemDisplayName,
        itemNumber,
        orderedQuantity,
        deliveredQuantity,
        remainingQuantity,
        unitMeasureName,
        unitMeasureId,
        enteredQuantity,
        enteredUnitMeasureId,
        enteredUnitMeasureName,
      ];
}
