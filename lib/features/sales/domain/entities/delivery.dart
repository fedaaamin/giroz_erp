import 'package:equatable/equatable.dart';

class DeliveryLineItem extends Equatable {
  const DeliveryLineItem({
    required this.name,
    required this.quantity,
    this.sku,
    this.unit = 'pcs',
  });

  final String name;
  final String? sku;
  final int quantity;
  final String unit;

  @override
  List<Object?> get props => [name, sku, quantity, unit];
}

class Delivery extends Equatable {
  const Delivery({
    required this.id,
    required this.number,
    required this.orderNumber,
    required this.customerName,
    required this.status,
    required this.deliveryDate,
    this.trackingNumber,
    this.driverName,
    this.phone,
    this.carrier,
    this.shippingAddress,
    this.packagesCount = 1,
    this.notes,
    this.createdAt,
    this.lineItems = const [],
  });

  final String id;
  final String number;
  final String orderNumber;
  final String customerName;
  final String status;
  final DateTime deliveryDate;
  final String? trackingNumber;
  final String? driverName;
  final String? phone;
  final String? carrier;
  final String? shippingAddress;
  final int packagesCount;
  final String? notes;
  final DateTime? createdAt;
  final List<DeliveryLineItem> lineItems;

  Delivery copyWith({
    String? id,
    String? number,
    String? orderNumber,
    String? customerName,
    String? status,
    DateTime? deliveryDate,
    String? trackingNumber,
    String? driverName,
    String? phone,
    String? carrier,
    String? shippingAddress,
    int? packagesCount,
    String? notes,
    DateTime? createdAt,
    List<DeliveryLineItem>? lineItems,
    bool clearTracking = false,
    bool clearDriver = false,
    bool clearPhone = false,
    bool clearCarrier = false,
    bool clearAddress = false,
    bool clearNotes = false,
  }) {
    return Delivery(
      id: id ?? this.id,
      number: number ?? this.number,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      status: status ?? this.status,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      trackingNumber:
          clearTracking ? null : (trackingNumber ?? this.trackingNumber),
      driverName: clearDriver ? null : (driverName ?? this.driverName),
      phone: clearPhone ? null : (phone ?? this.phone),
      carrier: clearCarrier ? null : (carrier ?? this.carrier),
      shippingAddress:
          clearAddress ? null : (shippingAddress ?? this.shippingAddress),
      packagesCount: packagesCount ?? this.packagesCount,
      notes: clearNotes ? null : (notes ?? this.notes),
      createdAt: createdAt ?? this.createdAt,
      lineItems: lineItems ?? this.lineItems,
    );
  }

  @override
  List<Object?> get props => [
        id,
        number,
        orderNumber,
        customerName,
        status,
        deliveryDate,
        trackingNumber,
        driverName,
        phone,
        carrier,
        shippingAddress,
        packagesCount,
        notes,
        createdAt,
        lineItems,
      ];
}
