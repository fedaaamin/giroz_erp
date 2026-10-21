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
    this.deliveredQuantity = 0,
    this.lineTotal,
    this.issueNote,
  });

  final String id;
  final String itemId;
  final String name;
  final String? sku;
  final double quantity;
  final double deliveredQuantity;
  final String unit;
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
    unitPrice,
    lineTotal,
    issueNote,
  ];
}
