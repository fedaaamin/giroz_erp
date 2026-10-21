import 'package:giroz_erp/features/sales/data/models/delivery.dart';

class DeliveryCreateResult {
  const DeliveryCreateResult({
    required this.delivery,
    this.message = '',
  });

  final Delivery delivery;
  final String message;
}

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

class DeliveryCreateRequest {
  const DeliveryCreateRequest({
    required this.salesOrderId,
    required this.shipDate,
    required this.status,
    required this.items,
    this.notes = '',
  });

  final String salesOrderId;
  final DateTime shipDate;
  final String notes;
  final int status;
  final List<DeliveryCreateItem> items;

  Map<String, dynamic> toJson() {
    return {
      'SalesOrderId': salesOrderId,
      'ShipDate': deliveryUtcShipDate(shipDate),
      'Notes': notes,
      'Status': status,
      'Items': [for (final item in items) item.toJson()],
    };
  }
}

String deliveryUtcShipDate(DateTime value) {
  final utc = value.toUtc();
  final year = utc.year.toString().padLeft(4, '0');
  final month = utc.month.toString().padLeft(2, '0');
  final day = utc.day.toString().padLeft(2, '0');
  final hour = utc.hour.toString().padLeft(2, '0');
  final minute = utc.minute.toString().padLeft(2, '0');
  final second = utc.second.toString().padLeft(2, '0');
  final millisecond = utc.millisecond.toString().padLeft(3, '0');
  return '$year-$month-${day}T$hour:$minute:$second.${millisecond}Z';
}
