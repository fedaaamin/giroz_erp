import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class EligibleDelivery extends Equatable {
  const EligibleDelivery({
    required this.deliveryId,
    required this.deliveryNumber,
    required this.salesOrderNumber,
    required this.customerName,
    required this.totalAmount,
    this.customerId = '',
    this.deliveryDate,
    this.itemsCount = 0,
  });

  final String deliveryId;
  final String deliveryNumber;
  final String salesOrderNumber;
  final String customerId;
  final String customerName;
  final DateTime? deliveryDate;
  final int itemsCount;
  final double totalAmount;

  factory EligibleDelivery.fromJson(Map<String, dynamic> json) {
    return EligibleDelivery(
      deliveryId: jsonText(jsonAt(json, 'DeliveryId')),
      deliveryNumber: jsonText(jsonAt(json, 'DeliveryNumber')),
      salesOrderNumber: jsonText(jsonAt(json, 'SalesOrderNumber')),
      customerId: jsonText(jsonAt(json, 'CustomerId')),
      customerName: jsonText(jsonAt(json, 'CustomerName')),
      deliveryDate: jsonDate(jsonAt(json, 'DeliveryDate')),
      itemsCount: jsonInt(jsonAt(json, 'ItemsCount')),
      totalAmount: jsonNumber(jsonAt(json, 'TotalAmount')),
    );
  }

  @override
  List<Object?> get props => [
        deliveryId,
        deliveryNumber,
        salesOrderNumber,
        customerId,
        customerName,
        deliveryDate,
        itemsCount,
        totalAmount,
      ];
}


