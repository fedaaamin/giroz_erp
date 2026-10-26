import 'package:equatable/equatable.dart';

class ReturnLineItem extends Equatable {
  const ReturnLineItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.id = '',
    this.itemId = '',
    this.sku,
    this.unit = '',
    this.unitMeasureId = '',
    this.deliveredQuantity = 0,
    this.lineTotal,
    this.issueNote,
    double? enteredQuantity,
    String? enteredUnitMeasureId,
    String? enteredUnitMeasureName,
  })  : enteredQuantity = enteredQuantity ?? quantity,
        enteredUnitMeasureId = enteredUnitMeasureId ?? unitMeasureId,
        enteredUnitMeasureName = enteredUnitMeasureName ?? unit;

  final String id;
  final String itemId;
  final String name;
  final String? sku;
  final double quantity;
  final double deliveredQuantity;
  final String unit;
  final String unitMeasureId;
  final double enteredQuantity;
  final String enteredUnitMeasureId;
  final String enteredUnitMeasureName;
  final double unitPrice;
  final double? lineTotal;
  final String? issueNote;

  double get total => lineTotal ?? 0;

  @override
  List<Object?> get props => [
    id,
    itemId,
    name,
    sku,
    quantity,
    deliveredQuantity,
    unit,
    unitMeasureId,
    enteredQuantity,
    enteredUnitMeasureId,
    enteredUnitMeasureName,
    unitPrice,
    lineTotal,
    issueNote,
  ];
}
