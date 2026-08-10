import 'package:equatable/equatable.dart';

class Delivery extends Equatable {
  const Delivery({
    required this.id,
    required this.number,
    required this.orderNumber,
    required this.customerName,
    required this.status,
    required this.deliveryDate,
  });

  final String id;
  final String number;
  final String orderNumber;
  final String customerName;
  final String status;
  final DateTime deliveryDate;

  Delivery copyWith({
    String? id,
    String? number,
    String? orderNumber,
    String? customerName,
    String? status,
    DateTime? deliveryDate,
  }) {
    return Delivery(
      id: id ?? this.id,
      number: number ?? this.number,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      status: status ?? this.status,
      deliveryDate: deliveryDate ?? this.deliveryDate,
    );
  }

  @override
  List<Object?> get props =>
      [id, number, orderNumber, customerName, status, deliveryDate];
}
