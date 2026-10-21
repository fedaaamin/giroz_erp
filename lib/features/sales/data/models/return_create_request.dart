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

class CreateSalesReturnRequest {
  const CreateSalesReturnRequest({
    required this.deliveryId,
    required this.requestDate,
    required this.items,
    this.reason,
    this.notes,
  });

  final String deliveryId;
  final DateTime requestDate;
  final String? reason;
  final String? notes;
  final List<CreateSalesReturnItem> items;

  Map<String, dynamic> toJson() {
    return {
      'DeliveryId': deliveryId,
      'RequestDate': requestDate.toUtc().toIso8601String(),
      'Reason': reason ?? '',
      'Notes': notes ?? '',
      'Items': [for (final item in items) item.toJson()],
    };
  }
}
