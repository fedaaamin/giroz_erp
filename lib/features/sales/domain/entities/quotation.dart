import 'package:equatable/equatable.dart';

class Quotation extends Equatable {
  const Quotation({
    required this.id,
    required this.number,
    required this.customerName,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.notes,
  });

  final String id;
  final String number;
  final String customerName;
  final double amount;
  final String status;
  final DateTime createdAt;
  final String? notes;

  Quotation copyWith({
    String? id,
    String? number,
    String? customerName,
    double? amount,
    String? status,
    DateTime? createdAt,
    String? notes,
  }) {
    return Quotation(
      id: id ?? this.id,
      number: number ?? this.number,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props =>
      [id, number, customerName, amount, status, createdAt, notes];
}
