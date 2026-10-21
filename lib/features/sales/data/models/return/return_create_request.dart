import 'package:giroz_erp/features/sales/data/models/return/create_sales_return_item.dart';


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
