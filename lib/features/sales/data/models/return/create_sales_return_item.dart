
class CreateSalesReturnItem {
  const CreateSalesReturnItem({
    required this.deliveryItemId,
    required this.itemId,
    required this.quantity,
    required this.unitPrice,
    this.issueNote,
  });

  final String deliveryItemId;
  final String itemId;
  final double quantity;
  final double unitPrice;
  final String? issueNote;

  Map<String, dynamic> toJson() {
    return {
      'DeliveryItemId': deliveryItemId,
      'ItemId': itemId,
      'Quantity': quantity,
      'UnitPrice': unitPrice,
      'IssueNote': issueNote ?? '',
    };
  }
}
