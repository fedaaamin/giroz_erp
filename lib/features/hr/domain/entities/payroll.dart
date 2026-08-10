import 'package:equatable/equatable.dart';

class PayrollRecord extends Equatable {
  const PayrollRecord({
    required this.id,
    required this.employeeName,
    required this.period,
    required this.grossPay,
    required this.netPay,
    required this.status,
  });

  final String id;
  final String employeeName;
  final String period;
  final double grossPay;
  final double netPay;
  final String status;

  PayrollRecord copyWith({
    String? id,
    String? employeeName,
    String? period,
    double? grossPay,
    double? netPay,
    String? status,
  }) {
    return PayrollRecord(
      id: id ?? this.id,
      employeeName: employeeName ?? this.employeeName,
      period: period ?? this.period,
      grossPay: grossPay ?? this.grossPay,
      netPay: netPay ?? this.netPay,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props =>
      [id, employeeName, period, grossPay, netPay, status];
}
