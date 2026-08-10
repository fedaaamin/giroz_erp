import 'package:equatable/equatable.dart';

class SalesOrder extends Equatable {
  const SalesOrder({
    required this.id,
    required this.number,
    required this.customerName,
    required this.amount,
    required this.status,
    required this.orderDate,
  });

  final String id;
  final String number;
  final String customerName;
  final double amount;
  final String status;
  final DateTime orderDate;

  SalesOrder copyWith({
    String? id,
    String? number,
    String? customerName,
    double? amount,
    String? status,
    DateTime? orderDate,
  }) {
    return SalesOrder(
      id: id ?? this.id,
      number: number ?? this.number,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      orderDate: orderDate ?? this.orderDate,
    );
  }

  @override
  List<Object?> get props =>
      [id, number, customerName, amount, status, orderDate];
}
