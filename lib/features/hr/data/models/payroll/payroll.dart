import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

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

  factory PayrollPeriod.fromJson(Map<String, dynamic> json) {
    final lines = <PayrollEmployeeLine>[];
    for (final map in jsonMaps(jsonAt(json, 'Payslips'))) {
      final line = PayrollEmployeeLine.fromJson(map);
      if (line.id.isEmpty) continue;
      lines.add(line);
    }
    return PayrollPeriod(
      id: jsonText(jsonAt(json, 'Id')),
      name: jsonText(jsonAt(json, 'Name')),
      startDate: jsonDate(jsonAt(json, 'StartDate')) ?? DateTime(1970),
      endDate: jsonDate(jsonAt(json, 'EndDate')) ?? DateTime(1970),
      totalGrossSalary: jsonNumber(jsonAt(json, 'TotalGrossSalary')),
      totalTaxes: jsonNumber(jsonAt(json, 'TotalTaxes')),
      totalBonuses: jsonNumber(jsonAt(json, 'TotalBonuses')),
      totalDeduction: jsonNumber(jsonAt(json, 'TotalDeductions')),
      totalNetSalary: jsonNumber(jsonAt(json, 'TotalNetSalary')),
      lines: lines,
    );
  }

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

class PagedPayrollPeriodsModel {
  const PagedPayrollPeriodsModel({
    this.items = const [],
    this.pageNumber = 1,
    this.pageSize = 20,
    this.totalCount = 0,
    this.totalPages = 0,
    this.hasNextPage = false,
  });

  final List<PayrollPeriod> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasNextPage;

  factory PagedPayrollPeriodsModel.fromJson(Map<String, dynamic> json) {
    final items = <PayrollPeriod>[];
    for (final map in jsonMaps(jsonAt(json, 'Items'))) {
      final period = PayrollPeriod.fromJson(map);
      if (period.id.isEmpty) continue;
      items.add(period);
    }
    return PagedPayrollPeriodsModel(
      items: items,
      pageNumber: jsonInt(jsonAt(json, 'PageNumber')),
      pageSize: jsonInt(jsonAt(json, 'PageSize')),
      totalCount: jsonInt(jsonAt(json, 'TotalCount')),
      totalPages: jsonInt(jsonAt(json, 'TotalPages')),
      hasNextPage: jsonFlag(jsonAt(json, 'HasNextPage')),
    );
  }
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
    this.accountNumber = '',
    this.issuedBankName = '',
    this.paidLoans = 0,
    this.unpaidLoans = 0,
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
  final String accountNumber;
  final String issuedBankName;
  final double paidLoans;
  final double unpaidLoans;
  final String paymentStatus;
  final bool confirmed;

  factory PayrollEmployeeLine.fromJson(Map<String, dynamic> json) {
    final status = jsonText(jsonAt(json, 'Status'));
    return PayrollEmployeeLine(
      id: jsonText(jsonAt(json, 'Id')),
      employeeName: jsonText(jsonAt(json, 'EmployeeName')),
      accountNumber: jsonText(jsonAt(json, 'AccountNumber')),
      issuedBankName: jsonText(jsonAt(json, 'IssuedBankName')),
      grossSalary: jsonNumber(jsonAt(json, 'GrossSalary')),
      taxes: jsonNumber(jsonAt(json, 'Taxes')),
      bonus: jsonNumber(jsonAt(json, 'BonusAmount')),
      deduction: jsonNumber(jsonAt(json, 'DeductionAmount')),
      insurance: 0,
      benefit: 0,
      netSalary: jsonNumber(jsonAt(json, 'NetSalary')),
      totalLoans: jsonNumber(jsonAt(json, 'TotalLoans')),
      paidLoans: jsonNumber(jsonAt(json, 'PaidLoans')),
      unpaidLoans: jsonNumber(jsonAt(json, 'UnpaidLoans')),
      paymentStatus: status.isEmpty ? 'Pending' : status,
      confirmed: status.toLowerCase() == 'confirmed',
    );
  }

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
    String? accountNumber,
    String? issuedBankName,
    double? paidLoans,
    double? unpaidLoans,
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
      accountNumber: accountNumber ?? this.accountNumber,
      issuedBankName: issuedBankName ?? this.issuedBankName,
      paidLoans: paidLoans ?? this.paidLoans,
      unpaidLoans: unpaidLoans ?? this.unpaidLoans,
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
        accountNumber,
        issuedBankName,
        paidLoans,
        unpaidLoans,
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
