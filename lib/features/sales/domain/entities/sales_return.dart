import 'package:equatable/equatable.dart';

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
  });

  final String id;
  final String number;
  final String orderNumber;
  final String customerName;
  final double amount;
  final String status;
  final DateTime returnDate;
  final String? reason;

  SalesReturn copyWith({
    String? id,
    String? number,
    String? orderNumber,
    String? customerName,
    double? amount,
    String? status,
    DateTime? returnDate,
    String? reason,
  }) {
    return SalesReturn(
      id: id ?? this.id,
      number: number ?? this.number,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      returnDate: returnDate ?? this.returnDate,
      reason: reason ?? this.reason,
    );
  }

  @override
  List<Object?> get props =>
      [id, number, orderNumber, customerName, amount, status, returnDate, reason];
}
