import 'package:giroz_erp/features/hr/data/models/attendance/attendance_tracking_model.dart';

class HrDashboardMetrics {
  const HrDashboardMetrics({
    this.totalEmployees = 0,
    this.employeeGrowthRate = 0,
    this.growthRateFormatted = '',
    this.totalPayroll = 0,
    this.totalPayrollFormatted = '',
    this.currencySymbol = '',
  });

  final int totalEmployees;
  final double employeeGrowthRate;
  final String growthRateFormatted;
  final double totalPayroll;
  final String totalPayrollFormatted;
  final String currencySymbol;

  factory HrDashboardMetrics.fromJson(Map<String, dynamic> json) {
    return HrDashboardMetrics(
      totalEmployees: _asInt(json['TotalEmployees']),
      employeeGrowthRate: _asDouble(json['EmployeeGrowthRate']),
      growthRateFormatted: '${json['GrowthRateFormatted'] ?? ''}'.trim(),
      totalPayroll: _asDouble(json['TotalPayroll']),
      totalPayrollFormatted: '${json['TotalPayrollFormatted'] ?? ''}'.trim(),
      currencySymbol: '${json['CurrencySymbol'] ?? ''}'.trim(),
    );
  }
}

class HrDepartmentPayrollItem {
  const HrDepartmentPayrollItem({
    required this.departmentId,
    required this.departmentName,
    this.totalPayroll = 0,
    this.totalPayrollFormatted = '',
    this.percentage = 0,
  });

  final int departmentId;
  final String departmentName;
  final double totalPayroll;
  final String totalPayrollFormatted;
  final double percentage;

  factory HrDepartmentPayrollItem.fromJson(Map<String, dynamic> json) {
    return HrDepartmentPayrollItem(
      departmentId: _asInt(json['DepartmentId']),
      departmentName: '${json['DepartmentName'] ?? ''}'.trim(),
      totalPayroll: _asDouble(json['TotalPayroll']),
      totalPayrollFormatted: '${json['TotalPayrollFormatted'] ?? ''}'.trim(),
      percentage: _asDouble(json['Percentage']),
    );
  }
}

class HrDepartmentPayrolls {
  const HrDepartmentPayrolls({
    this.dateRangeType = '',
    this.from,
    this.to,
    this.items = const [],
  });

  final String dateRangeType;
  final DateTime? from;
  final DateTime? to;
  final List<HrDepartmentPayrollItem> items;

  factory HrDepartmentPayrolls.fromJson(Map<String, dynamic> json) {
    return HrDepartmentPayrolls(
      dateRangeType: '${json['DateRangeType'] ?? ''}'.trim(),
      from: _asDate(json['From']),
      to: _asDate(json['To']),
      items: _mapList(json['Items'], HrDepartmentPayrollItem.fromJson),
    );
  }
}

class HrEmployeeDistributionItem {
  const HrEmployeeDistributionItem({
    required this.departmentId,
    required this.departmentName,
    this.employeeCount = 0,
    this.percentage = 0,
    this.displayText = '',
  });

  final int departmentId;
  final String departmentName;
  final int employeeCount;
  final double percentage;
  final String displayText;

  factory HrEmployeeDistributionItem.fromJson(Map<String, dynamic> json) {
    return HrEmployeeDistributionItem(
      departmentId: _asInt(json['DepartmentId']),
      departmentName: '${json['DepartmentName'] ?? ''}'.trim(),
      employeeCount: _asInt(json['EmployeeCount']),
      percentage: _asDouble(json['Percentage']),
      displayText: '${json['DisplayText'] ?? ''}'.trim(),
    );
  }
}

class HrRecentLeaveRequest {
  const HrRecentLeaveRequest({
    required this.id,
    this.employeeId = '',
    this.employeeName = '',
    this.avatarUrl,
    this.leaveType = '',
    this.status = '',
    this.statusCode = '',
    this.startDate,
    this.days = 0,
    this.createdAt,
  });

  final int id;
  final String employeeId;
  final String employeeName;
  final String? avatarUrl;
  final String leaveType;
  final String status;
  final String statusCode;
  final DateTime? startDate;
  final int days;
  final DateTime? createdAt;

  factory HrRecentLeaveRequest.fromJson(Map<String, dynamic> json) {
    final avatar = json['AvatarUrl']?.toString().trim();
    return HrRecentLeaveRequest(
      id: _asInt(json['Id']),
      employeeId: '${json['EmployeeId'] ?? ''}',
      employeeName: '${json['EmployeeName'] ?? ''}'.trim(),
      avatarUrl: (avatar == null || avatar.isEmpty) ? null : avatar,
      leaveType: '${json['LeaveType'] ?? ''}'.trim(),
      status: '${json['Status'] ?? ''}'.trim(),
      statusCode: '${json['StatusCode'] ?? ''}'.trim(),
      startDate: _asDate(json['StartDate']),
      days: _asInt(json['Days']),
      createdAt: DateTime.tryParse('${json['CreatedAt'] ?? ''}'),
    );
  }
}

class HrPayslipMonthlyData {
  const HrPayslipMonthlyData({
    this.payrollId,
    this.monthName = '',
    this.month = 0,
    this.year = 0,
    this.grossSalary = 0,
    this.netSalary = 0,
    this.bonuses = 0,
    this.taxes = 0,
  });

  final int? payrollId;
  final String monthName;
  final int month;
  final int year;
  final double grossSalary;
  final double netSalary;
  final double bonuses;
  final double taxes;

  factory HrPayslipMonthlyData.fromJson(Map<String, dynamic> json) {
    final payrollIdRaw = json['PayrollId'];
    return HrPayslipMonthlyData(
      payrollId: payrollIdRaw == null ? null : _asInt(payrollIdRaw),
      monthName: '${json['MonthName'] ?? ''}'.trim(),
      month: _asInt(json['Month']),
      year: _asInt(json['Year']),
      grossSalary: _asDouble(json['GrossSalary']),
      netSalary: _asDouble(json['NetSalary']),
      bonuses: _asDouble(json['Bonuses']),
      taxes: _asDouble(json['Taxes']),
    );
  }
}

class HrPayslipsAnalysis {
  const HrPayslipsAnalysis({
    this.employeeId = '',
    this.employeeName = '',
    this.dateRangeType = '',
    this.from,
    this.to,
    this.year = 0,
    this.monthlyData = const [],
    this.totalGrossSalary = 0,
    this.totalNetSalary = 0,
    this.totalBonuses = 0,
    this.totalTaxes = 0,
  });

  final String employeeId;
  final String employeeName;
  final String dateRangeType;
  final DateTime? from;
  final DateTime? to;
  final int year;
  final List<HrPayslipMonthlyData> monthlyData;
  final double totalGrossSalary;
  final double totalNetSalary;
  final double totalBonuses;
  final double totalTaxes;

  factory HrPayslipsAnalysis.fromJson(Map<String, dynamic> json) {
    return HrPayslipsAnalysis(
      employeeId: '${json['EmployeeId'] ?? ''}',
      employeeName: '${json['EmployeeName'] ?? ''}'.trim(),
      dateRangeType: '${json['DateRangeType'] ?? ''}'.trim(),
      from: _asDate(json['From']),
      to: _asDate(json['To']),
      year: _asInt(json['Year']),
      monthlyData: _mapList(json['MonthlyData'], HrPayslipMonthlyData.fromJson),
      totalGrossSalary: _asDouble(json['TotalGrossSalary']),
      totalNetSalary: _asDouble(json['TotalNetSalary']),
      totalBonuses: _asDouble(json['TotalBonuses']),
      totalTaxes: _asDouble(json['TotalTaxes']),
    );
  }
}

class HrDashboardOverview {
  const HrDashboardOverview({
    this.metrics = const HrDashboardMetrics(),
    this.departmentPayrolls = const HrDepartmentPayrolls(),
    this.attendanceTracking = const AttendanceTrackingModel(),
    this.employeeDistribution = const [],
    this.recentLeaveRequests = const [],
    this.payslipsAnalysis = const HrPayslipsAnalysis(),
  });

  final HrDashboardMetrics metrics;
  final HrDepartmentPayrolls departmentPayrolls;
  final AttendanceTrackingModel attendanceTracking;
  final List<HrEmployeeDistributionItem> employeeDistribution;
  final List<HrRecentLeaveRequest> recentLeaveRequests;
  final HrPayslipsAnalysis payslipsAnalysis;

  HrDashboardOverview copyWith({
    HrDashboardMetrics? metrics,
    HrDepartmentPayrolls? departmentPayrolls,
    AttendanceTrackingModel? attendanceTracking,
    List<HrEmployeeDistributionItem>? employeeDistribution,
    List<HrRecentLeaveRequest>? recentLeaveRequests,
    HrPayslipsAnalysis? payslipsAnalysis,
  }) {
    return HrDashboardOverview(
      metrics: metrics ?? this.metrics,
      departmentPayrolls: departmentPayrolls ?? this.departmentPayrolls,
      attendanceTracking: attendanceTracking ?? this.attendanceTracking,
      employeeDistribution: employeeDistribution ?? this.employeeDistribution,
      recentLeaveRequests: recentLeaveRequests ?? this.recentLeaveRequests,
      payslipsAnalysis: payslipsAnalysis ?? this.payslipsAnalysis,
    );
  }

  factory HrDashboardOverview.fromJson(Map<String, dynamic> json) {
    final metricsRaw = json['Metrics'];
    final payrollsRaw = json['DepartmentPayrolls'];
    final attendanceRaw = json['AttendanceTracking'];
    final payslipsRaw = json['PayslipsAnalysis'];

    return HrDashboardOverview(
      metrics: metricsRaw is Map
          ? HrDashboardMetrics.fromJson(Map<String, dynamic>.from(metricsRaw))
          : const HrDashboardMetrics(),
      departmentPayrolls: payrollsRaw is Map
          ? HrDepartmentPayrolls.fromJson(
              Map<String, dynamic>.from(payrollsRaw),
            )
          : const HrDepartmentPayrolls(),
      attendanceTracking: attendanceRaw is Map
          ? AttendanceTrackingModel.fromJson(
              Map<String, dynamic>.from(attendanceRaw),
            )
          : const AttendanceTrackingModel(),
      employeeDistribution: _mapList(
        json['EmployeeDistribution'],
        HrEmployeeDistributionItem.fromJson,
      ),
      recentLeaveRequests: _mapList(
        json['RecentLeaveRequests'],
        HrRecentLeaveRequest.fromJson,
      ),
      payslipsAnalysis: payslipsRaw is Map
          ? HrPayslipsAnalysis.fromJson(Map<String, dynamic>.from(payslipsRaw))
          : const HrPayslipsAnalysis(),
    );
  }
}

List<T> _mapList<T>(Object? raw, T Function(Map<String, dynamic> json) parse) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map) parse(Map<String, dynamic>.from(item)),
  ];
}

DateTime? _asDate(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  if (text.isEmpty) return null;
  return DateTime.tryParse(text);
}

int _asInt(Object? value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

double _asDouble(Object? value) {
  if (value == null) return 0;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}
