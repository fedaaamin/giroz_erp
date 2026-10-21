
class DeliveryCreateItem {
  const DeliveryCreateItem({
    required this.salesOrderItemId,
    required this.quantity,
    required this.itemId,
    this.unitMeasureId = '',
    this.notes = '',
  });

  final String salesOrderItemId;
  final double quantity;
  final String itemId;
  final String unitMeasureId;
  final String notes;

  Map<String, dynamic> toJson() {
    return {
      'SalesOrderItemId': salesOrderItemId,
      'Quantity': quantity,
      'UnitMeasureId': unitMeasureId,
      'Notes': notes,
    };
  }
}
