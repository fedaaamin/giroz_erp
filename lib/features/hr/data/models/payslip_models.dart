class PayslipComponentModel {
  const PayslipComponentModel({
    required this.name,
    this.description,
    this.amount,
    this.type,
  });

  final String name;
  final String? description;
  final double? amount;
  final String? type;

  bool get isBonus {
    final t = (type ?? '').toLowerCase();
    final n = name.toLowerCase();
    return t.contains('bonus') ||
        n.contains('bonus') ||
        t.contains('مكاف') ||
        n.contains('مكاف');
  }

  bool get isAllowance {
    final t = (type ?? '').toLowerCase();
    final n = name.toLowerCase();
    return t.contains('allowance') ||
        n.contains('allowance') ||
        t.contains('بدل') ||
        n.contains('بدل');
  }

  factory PayslipComponentModel.fromJson(Map<String, dynamic> json) {
    return PayslipComponentModel(
      name: (json['Name'] ??
              json['name'] ??
              json['Title'] ??
              json['title'] ??
              json['Label'] ??
              json['label'] ??
              json['ComponentName'] ??
              json['componentName'] ??
              '')
          .toString()
          .trim(),
      description: (json['Description'] ??
              json['description'] ??
              json['Notes'] ??
              json['notes'])
          ?.toString(),
      amount: _asDouble(
        json['Amount'] ?? json['amount'] ?? json['Value'] ?? json['value'],
      ),
      type: (json['Type'] ??
              json['type'] ??
              json['ComponentType'] ??
              json['componentType'] ??
              json['Category'] ??
              json['category'])
          ?.toString(),
    );
  }
}

class PayslipListItemModel {
  const PayslipListItemModel({
    required this.id,
    this.periodName,
    this.payrollDate,
    this.grossSalary,
    this.netSalary,
    this.totalBonus,
    this.totalDeductions,
    this.status,
    this.isCurrent = false,
  });

  final int id;
  final String? periodName;
  final DateTime? payrollDate;
  final double? grossSalary;
  final double? netSalary;
  final double? totalBonus;
  final double? totalDeductions;
  final String? status;
  final bool isCurrent;

  factory PayslipListItemModel.fromJson(Map<String, dynamic> json) {
    return PayslipListItemModel(
      id: _asInt(json['Id'] ?? json['id']) ?? 0,
      periodName: (json['PeriodName'] ?? json['periodName'])?.toString(),
      payrollDate: _asDate(json['PayrollDate'] ?? json['payrollDate']),
      grossSalary: _asDouble(json['GrossSalary'] ?? json['grossSalary']),
      netSalary: _asDouble(json['NetSalary'] ?? json['netSalary']),
      totalBonus: _asDouble(
        json['TotalBonus'] ??
            json['totalBonus'] ??
            json['Bonus'] ??
            json['bonus'] ??
            json['Bonuses'] ??
            json['bonuses'],
      ),
      totalDeductions: _asDouble(
        json['TotalDeductions'] ?? json['totalDeductions'],
      ),
      status: (json['Status'] ?? json['status'])?.toString(),
      isCurrent: json['IsCurrent'] == true ||
          json['isCurrent']?.toString().toLowerCase() == 'true',
    );
  }
}

class PagedPayslipsModel {
  const PagedPayslipsModel({
    this.items = const [],
    this.pageNumber = 1,
    this.pageSize = 20,
    this.totalCount = 0,
    this.totalPages = 0,
    this.hasNextPage = false,
  });

  final List<PayslipListItemModel> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasNextPage;

  factory PagedPayslipsModel.fromJson(Map<String, dynamic> json) {
    final raw = json['Items'] ?? json['items'];
    final items = <PayslipListItemModel>[];
    if (raw is List) {
      for (final e in raw) {
        if (e is! Map) continue;
        final item =
            PayslipListItemModel.fromJson(Map<String, dynamic>.from(e));
        if (item.id <= 0) continue;
        items.add(item);
      }
    }
    return PagedPayslipsModel(
      items: items,
      pageNumber: _asInt(json['PageNumber'] ?? json['pageNumber']) ?? 1,
      pageSize: _asInt(json['PageSize'] ?? json['pageSize']) ?? 20,
      totalCount: _asInt(json['TotalCount'] ?? json['totalCount']) ?? 0,
      totalPages: _asInt(json['TotalPages'] ?? json['totalPages']) ?? 0,
      hasNextPage: json['HasNextPage'] == true ||
          json['hasNextPage']?.toString().toLowerCase() == 'true',
    );
  }
}

class PayslipDetailModel {
  const PayslipDetailModel({
    required this.id,
    this.periodName,
    this.payrollDate,
    this.basicSalary,
    this.grossSalary,
    this.earnings = const [],
    this.bonuses = const [],
    this.totalBonus,
    this.totalDeductions,
    this.deductions = const [],
    this.taxes,
    this.insuranceAmount,
    this.loanDeduction,
    this.remainingLoanAmount,
    this.netSalary,
    this.status,
    this.isConfirmed = false,
    this.workingDays,
    this.presentDays,
    this.absentDays,
    this.overtimeHours,
    this.overtimeAmount,
    this.currency,
    this.employeeName,
    this.department,
    this.notes,
  });

  final int id;
  final String? periodName;
  final DateTime? payrollDate;
  final double? basicSalary;
  final double? grossSalary;
  final List<PayslipComponentModel> earnings;
  final List<PayslipComponentModel> bonuses;
  final double? totalBonus;
  final double? totalDeductions;
  final List<PayslipComponentModel> deductions;
  final double? taxes;
  final double? insuranceAmount;
  final double? loanDeduction;
  final double? remainingLoanAmount;
  final double? netSalary;
  final String? status;
  final bool isConfirmed;
  final int? workingDays;
  final int? presentDays;
  final int? absentDays;
  final double? overtimeHours;
  final double? overtimeAmount;
  final String? currency;
  final String? employeeName;
  final String? department;
  final String? notes;

  List<PayslipComponentModel> get bonusItems {
    if (bonuses.isNotEmpty) return bonuses;
    return earnings.where((e) => e.isBonus).toList();
  }

  List<PayslipComponentModel> get otherEarnings =>
      earnings.where((e) => !e.isBonus).toList();

  double get resolvedTotalBonus {
    if (totalBonus != null) return totalBonus!;
    return bonusItems.fold<double>(0, (s, e) => s + (e.amount ?? 0));
  }

  double get resolvedTotalDeductions {
    if (totalDeductions != null) return totalDeductions!;
    final fromList = deductions.fold<double>(0, (s, e) => s + (e.amount ?? 0));
    if (fromList > 0) return fromList;
    final extras = (taxes ?? 0) + (insuranceAmount ?? 0) + (loanDeduction ?? 0);
    if (extras > 0) return extras;
    final g = grossSalary;
    final n = netSalary;
    if (g != null && n != null && g > n) return g - n;
    return 0;
  }

  factory PayslipDetailModel.fromJson(Map<String, dynamic> json) {
    final earnings = _components(json['Earnings'] ?? json['earnings']);
    final bonusList = _components(
      json['Bonuses'] ?? json['bonuses'] ?? json['BonusItems'] ?? json['bonusItems'],
    );
    return PayslipDetailModel(
      id: _asInt(json['Id'] ?? json['id']) ?? 0,
      periodName: (json['PeriodName'] ?? json['periodName'])?.toString(),
      payrollDate: _asDate(json['PayrollDate'] ?? json['payrollDate']),
      basicSalary: _asDouble(json['BasicSalary'] ?? json['basicSalary']),
      grossSalary: _asDouble(json['GrossSalary'] ?? json['grossSalary']),
      earnings: earnings,
      bonuses: bonusList,
      totalBonus: _asDouble(
        json['TotalBonus'] ??
            json['totalBonus'] ??
            json['Bonus'] ??
            json['bonus'] ??
            json['BonusAmount'] ??
            json['bonusAmount'],
      ),
      totalDeductions:
          _asDouble(json['TotalDeductions'] ?? json['totalDeductions']),
      deductions: _components(json['Deductions'] ?? json['deductions']),
      taxes: _asDouble(json['Taxes'] ?? json['taxes']),
      insuranceAmount:
          _asDouble(json['InsuranceAmount'] ?? json['insuranceAmount']),
      loanDeduction: _asDouble(json['LoanDeduction'] ?? json['loanDeduction']),
      remainingLoanAmount: _asDouble(
        json['RemainingLoanAmount'] ?? json['remainingLoanAmount'],
      ),
      netSalary: _asDouble(json['NetSalary'] ?? json['netSalary']),
      status: (json['Status'] ?? json['status'])?.toString(),
      isConfirmed: json['IsConfirmed'] == true ||
          json['isConfirmed']?.toString().toLowerCase() == 'true',
      workingDays: _asInt(json['WorkingDays'] ?? json['workingDays']),
      presentDays: _asInt(json['PresentDays'] ?? json['presentDays']),
      absentDays: _asInt(json['AbsentDays'] ?? json['absentDays']),
      overtimeHours: _asDouble(json['OvertimeHours'] ?? json['overtimeHours']),
      overtimeAmount: _asDouble(
        json['OvertimeAmount'] ??
            json['overtimeAmount'] ??
            json['OvertimePay'] ??
            json['overtimePay'],
      ),
      currency: (json['Currency'] ?? json['currency'])?.toString(),
      employeeName: (json['EmployeeName'] ??
              json['employeeName'] ??
              json['FullName'] ??
              json['fullName'])
          ?.toString(),
      department: (json['Department'] ??
              json['department'] ??
              json['DepartmentName'] ??
              json['departmentName'])
          ?.toString(),
      notes: (json['Notes'] ?? json['notes'] ?? json['Remark'] ?? json['remark'])
          ?.toString(),
    );
  }
}

class MonthlyPayslipSummaryModel {
  const MonthlyPayslipSummaryModel({
    this.month,
    this.monthName,
    this.netSalary,
    this.hasPayslip = false,
    this.payslipId,
  });

  final int? month;
  final String? monthName;
  final double? netSalary;
  final bool hasPayslip;
  final int? payslipId;

  factory MonthlyPayslipSummaryModel.fromJson(Map<String, dynamic> json) {
    return MonthlyPayslipSummaryModel(
      month: _asInt(json['Month'] ?? json['month']),
      monthName: (json['MonthName'] ?? json['monthName'])?.toString(),
      netSalary: _asDouble(json['NetSalary'] ?? json['netSalary']),
      hasPayslip: json['HasPayslip'] == true ||
          json['hasPayslip']?.toString().toLowerCase() == 'true',
      payslipId: _asInt(json['PayslipId'] ?? json['payslipId']),
    );
  }
}

class YearlyPayslipSummaryModel {
  const YearlyPayslipSummaryModel({
    this.year,
    this.totalGrossSalary,
    this.totalNetSalary,
    this.totalTaxes,
    this.totalInsurance,
    this.totalLoanRepayments,
    this.totalBonus,
    this.totalDeductions,
    this.monthlySummaries = const [],
  });

  final int? year;
  final double? totalGrossSalary;
  final double? totalNetSalary;
  final double? totalTaxes;
  final double? totalInsurance;
  final double? totalLoanRepayments;
  final double? totalBonus;
  final double? totalDeductions;
  final List<MonthlyPayslipSummaryModel> monthlySummaries;

  factory YearlyPayslipSummaryModel.fromJson(Map<String, dynamic> json) {
    final raw = json['MonthlySummaries'] ?? json['monthlySummaries'];
    final months = <MonthlyPayslipSummaryModel>[];
    if (raw is List) {
      for (final e in raw) {
        if (e is! Map) continue;
        months.add(
          MonthlyPayslipSummaryModel.fromJson(Map<String, dynamic>.from(e)),
        );
      }
    }
    return YearlyPayslipSummaryModel(
      year: _asInt(json['Year'] ?? json['year']),
      totalGrossSalary:
          _asDouble(json['TotalGrossSalary'] ?? json['totalGrossSalary']),
      totalNetSalary:
          _asDouble(json['TotalNetSalary'] ?? json['totalNetSalary']),
      totalTaxes: _asDouble(json['TotalTaxes'] ?? json['totalTaxes']),
      totalInsurance:
          _asDouble(json['TotalInsurance'] ?? json['totalInsurance']),
      totalLoanRepayments: _asDouble(
        json['TotalLoanRepayments'] ?? json['totalLoanRepayments'],
      ),
      totalBonus: _asDouble(
        json['TotalBonus'] ??
            json['totalBonus'] ??
            json['TotalBonuses'] ??
            json['totalBonuses'],
      ),
      totalDeductions: _asDouble(
        json['TotalDeductions'] ?? json['totalDeductions'],
      ),
      monthlySummaries: months,
    );
  }
}

List<PayslipComponentModel> _components(Object? raw) {
  if (raw is! List) return const [];
  final out = <PayslipComponentModel>[];
  for (final e in raw) {
    if (e is! Map) continue;
    out.add(PayslipComponentModel.fromJson(Map<String, dynamic>.from(e)));
  }
  return out;
}

int? _asInt(Object? v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

double? _asDouble(Object? v) {
  if (v == null) return null;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

DateTime? _asDate(Object? v) {
  if (v == null) return null;
  return DateTime.tryParse(v.toString());
}
