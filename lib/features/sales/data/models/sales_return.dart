import 'package:equatable/equatable.dart';

class ReturnLineItem extends Equatable {
  const ReturnLineItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.sku,
    this.unit = 'pcs',
  });

  final String name;
  final String? sku;
  final int quantity;
  final String unit;
  final double unitPrice;

  double get total => quantity * unitPrice;

  @override
  List<Object?> get props => [name, sku, quantity, unit, unitPrice];
}

class SalesReturn extends Equatable {
  const SalesReturn({
    required this.id,
    required this.number,
    required this.orderNumber,
    required this.customerName,
    required this.amount,
    required this.status,
    required this.returnDate,
    this.reason,
    this.refundMethod,
    this.warehouse,
    this.approvedBy,
    this.phone,
    this.pickupAddress,
    this.notes,
    this.createdAt,
    this.lineItems = const [],
  });

  final String id;
  final String number;
  final String orderNumber;
  final String customerName;
  final double amount;
  final String status;
  final DateTime returnDate;
  final String? reason;
  final String? refundMethod;
  final String? warehouse;
  final String? approvedBy;
  final String? phone;
  final String? pickupAddress;
  final String? notes;
  final DateTime? createdAt;
  final List<ReturnLineItem> lineItems;

  SalesReturn copyWith({
    String? id,
    String? number,
    String? orderNumber,
    String? customerName,
    double? amount,
    String? status,
    DateTime? returnDate,
    String? reason,
    String? refundMethod,
    String? warehouse,
    String? approvedBy,
    String? phone,
    String? pickupAddress,
    String? notes,
    DateTime? createdAt,
    List<ReturnLineItem>? lineItems,
    bool clearReason = false,
    bool clearRefundMethod = false,
    bool clearWarehouse = false,
    bool clearApprovedBy = false,
    bool clearPhone = false,
    bool clearPickupAddress = false,
    bool clearNotes = false,
  }) {
    return SalesReturn(
      id: id ?? this.id,
      number: number ?? this.number,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      returnDate: returnDate ?? this.returnDate,
      reason: clearReason ? null : (reason ?? this.reason),
      refundMethod:
          clearRefundMethod ? null : (refundMethod ?? this.refundMethod),
      warehouse: clearWarehouse ? null : (warehouse ?? this.warehouse),
      approvedBy: clearApprovedBy ? null : (approvedBy ?? this.approvedBy),
      phone: clearPhone ? null : (phone ?? this.phone),
      pickupAddress:
          clearPickupAddress ? null : (pickupAddress ?? this.pickupAddress),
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
        amount,
        status,
        returnDate,
        reason,
        refundMethod,
        warehouse,
        approvedBy,
        phone,
        pickupAddress,
        notes,
        createdAt,
        lineItems,
      ];
}
