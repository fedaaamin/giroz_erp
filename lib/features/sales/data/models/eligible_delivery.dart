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
  });

  final String deliveryItemId;
  final String itemId;
  final String itemDisplayName;
  final double deliveredQuantity;
  final double alreadyReturnedQuantity;
  final double maxReturnableQuantity;
  final double unitPrice;
  final String unitMeasureName;

  factory ReturnableDeliveryItem.fromJson(Map<String, dynamic> json) {
    return ReturnableDeliveryItem(
      deliveryItemId: jsonText(jsonAt(json, 'DeliveryItemId')),
      itemId: jsonText(jsonAt(json, 'ItemId')),
      itemDisplayName: jsonText(jsonAt(json, 'ItemDisplayName')),
      deliveredQuantity: jsonNumber(jsonAt(json, 'DeliveredQuantity')),
      alreadyReturnedQuantity: jsonNumber(
        jsonAt(json, 'AlreadyReturnedQuantity'),
      ),
      maxReturnableQuantity: jsonNumber(jsonAt(json, 'MaxReturnableQuantity')),
      unitPrice: jsonNumber(jsonAt(json, 'UnitPrice')),
      unitMeasureName: jsonText(jsonAt(json, 'UnitMeasureName')),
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
      ];
}

class EligibleDeliveryPage extends Equatable {
  const EligibleDeliveryPage({
    required this.items,
    required this.pageNumber,
    required this.hasNextPage,
  });

  final List<EligibleDelivery> items;
  final int pageNumber;
  final bool hasNextPage;

  @override
  List<Object?> get props => [items, pageNumber, hasNextPage];
}
