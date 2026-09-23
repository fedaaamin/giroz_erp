import 'package:equatable/equatable.dart';

/// One payroll cycle (list card).
class PayrollPeriod extends Equatable {
  const PayrollPeriod({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.totalGrossSalary,
    required this.totalTaxes,
    required this.totalBonuses,
    required this.totalDeduction,
    required this.totalNetSalary,
    this.cycleType = 'Monthly',
    this.lines = const [],
  });

  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final double totalGrossSalary;
  final double totalTaxes;
  final double totalBonuses;
  final double totalDeduction;
  final double totalNetSalary;
  final String cycleType;
  final List<PayrollEmployeeLine> lines;

  PayrollPeriod copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    double? totalGrossSalary,
    double? totalTaxes,
    double? totalBonuses,
    double? totalDeduction,
    double? totalNetSalary,
    String? cycleType,
    List<PayrollEmployeeLine>? lines,
  }) {
    return PayrollPeriod(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      totalGrossSalary: totalGrossSalary ?? this.totalGrossSalary,
      totalTaxes: totalTaxes ?? this.totalTaxes,
      totalBonuses: totalBonuses ?? this.totalBonuses,
      totalDeduction: totalDeduction ?? this.totalDeduction,
      totalNetSalary: totalNetSalary ?? this.totalNetSalary,
      cycleType: cycleType ?? this.cycleType,
      lines: lines ?? this.lines,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        startDate,
        endDate,
        totalGrossSalary,
        totalTaxes,
        totalBonuses,
        totalDeduction,
        totalNetSalary,
        cycleType,
        lines,
      ];
}

/// Employee row inside a payroll period (detail).
class PayrollEmployeeLine extends Equatable {
  const PayrollEmployeeLine({
    required this.id,
    required this.employeeName,
    required this.grossSalary,
    required this.taxes,
    required this.bonus,
    required this.deduction,
    required this.insurance,
    required this.benefit,
    required this.netSalary,
    required this.totalLoans,
    this.paymentStatus = 'Pending',
    this.confirmed = false,
  });

  final String id;
  final String employeeName;
  final double grossSalary;
  final double taxes;
  final double bonus;
  final double deduction;
  final double insurance;
  final double benefit;
  final double netSalary;
  final double totalLoans;
  final String paymentStatus;
  final bool confirmed;

  PayrollEmployeeLine copyWith({
    String? id,
    String? employeeName,
    double? grossSalary,
    double? taxes,
    double? bonus,
    double? deduction,
    double? insurance,
    double? benefit,
    double? netSalary,
    double? totalLoans,
    String? paymentStatus,
    bool? confirmed,
  }) {
    return PayrollEmployeeLine(
      id: id ?? this.id,
      employeeName: employeeName ?? this.employeeName,
      grossSalary: grossSalary ?? this.grossSalary,
      taxes: taxes ?? this.taxes,
      bonus: bonus ?? this.bonus,
      deduction: deduction ?? this.deduction,
      insurance: insurance ?? this.insurance,
      benefit: benefit ?? this.benefit,
      netSalary: netSalary ?? this.netSalary,
      totalLoans: totalLoans ?? this.totalLoans,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      confirmed: confirmed ?? this.confirmed,
    );
  }

  @override
  List<Object?> get props => [
        id,
        employeeName,
        grossSalary,
        taxes,
        bonus,
        deduction,
        insurance,
        benefit,
        netSalary,
        totalLoans,
        paymentStatus,
        confirmed,
      ];
}

/// Legacy single-row payroll (kept for older mock helpers).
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
