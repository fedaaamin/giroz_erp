import 'package:equatable/equatable.dart';

class Opportunity extends Equatable {
  const Opportunity({
    required this.id,
    required this.title,
    required this.customerName,
    required this.amount,
    required this.stage,
    required this.status,
    required this.closeDate,
  });

  final String id;
  final String title;
  final String customerName;
  final double amount;
  final String stage;
  final String status;
  final DateTime closeDate;

  Opportunity copyWith({
    String? id,
    String? title,
    String? customerName,
    double? amount,
    String? stage,
    String? status,
    DateTime? closeDate,
  }) {
    return Opportunity(
      id: id ?? this.id,
      title: title ?? this.title,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      stage: stage ?? this.stage,
      status: status ?? this.status,
      closeDate: closeDate ?? this.closeDate,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, customerName, amount, stage, status, closeDate];
}
