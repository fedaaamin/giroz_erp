class HrDashboardIdName {
  const HrDashboardIdName({required this.id, required this.name});

  final int id;
  final String name;

  factory HrDashboardIdName.fromJson(Map<String, dynamic> json) {
    return HrDashboardIdName(
      id: _asInt(json['Id']),
      name: '${json['Name'] ?? ''}'.trim(),
    );
  }
}

class HrDashboardStringIdName {
  const HrDashboardStringIdName({required this.id, required this.name});

  final String id;
  final String name;

  factory HrDashboardStringIdName.fromJson(Map<String, dynamic> json) {
    return HrDashboardStringIdName(
      id: '${json['Id'] ?? ''}'.trim(),
      name: '${json['Name'] ?? ''}'.trim(),
    );
  }
}

class HrDashboardEmployeeLookup {
  const HrDashboardEmployeeLookup({
    required this.id,
    required this.name,
    required this.departmentName,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String departmentName;
  final String? avatarUrl;

  factory HrDashboardEmployeeLookup.fromJson(Map<String, dynamic> json) {
    final avatar = json['AvatarUrl']?.toString().trim();
    return HrDashboardEmployeeLookup(
      id: '${json['Id'] ?? ''}',
      name: '${json['Name'] ?? ''}'.trim(),
      departmentName: '${json['DepartmentName'] ?? ''}'.trim(),
      avatarUrl: (avatar == null || avatar.isEmpty) ? null : avatar,
    );
  }
}

class HrDashboardPayrollLookup {
  const HrDashboardPayrollLookup({
    required this.id,
    required this.name,
    this.startDate,
    this.endDate,
  });

  final int id;
  final String name;
  final DateTime? startDate;
  final DateTime? endDate;

  factory HrDashboardPayrollLookup.fromJson(Map<String, dynamic> json) {
    return HrDashboardPayrollLookup(
      id: _asInt(json['Id']),
      name: '${json['Name'] ?? ''}'.trim(),
      startDate: DateTime.tryParse('${json['StartDate'] ?? ''}'),
      endDate: DateTime.tryParse('${json['EndDate'] ?? ''}'),
    );
  }
}

class HrDashboardMonthLookup {
  const HrDashboardMonthLookup({
    required this.number,
    required this.name,
    required this.shortName,
  });

  final int number;
  final String name;
  final String shortName;

  factory HrDashboardMonthLookup.fromJson(Map<String, dynamic> json) {
    return HrDashboardMonthLookup(
      number: _asInt(json['Number']),
      name: '${json['Name'] ?? ''}'.trim(),
      shortName: '${json['ShortName'] ?? ''}'.trim(),
    );
  }
}

class HrDashboardFilterLookups {
  const HrDashboardFilterLookups({
    this.departments = const [],
    this.employees = const [],
    this.payrolls = const [],
    this.leaveTypes = const [],
    this.leaveStatuses = const [],
    this.availableYears = const [],
    this.months = const [],
    this.dateRangeTypes = const [],
  });

  final List<HrDashboardIdName> departments;
  final List<HrDashboardEmployeeLookup> employees;
  final List<HrDashboardPayrollLookup> payrolls;
  final List<HrDashboardIdName> leaveTypes;
  final List<String> leaveStatuses;
  final List<int> availableYears;
  final List<HrDashboardMonthLookup> months;
  final List<HrDashboardStringIdName> dateRangeTypes;

  factory HrDashboardFilterLookups.fromJson(Map<String, dynamic> json) {
    return HrDashboardFilterLookups(
      departments: _idNames(json['Departments']),
      employees: _employees(json['Employees']),
      payrolls: _payrolls(json['Payrolls']),
      leaveTypes: _idNames(json['LeaveTypes']),
      leaveStatuses: _strings(json['LeaveStatuses']),
      availableYears: _ints(json['AvailableYears']),
      months: _months(json['Months']),
      dateRangeTypes: _stringIdNames(json['DateRangeTypes']),
    );
  }
}

List<HrDashboardIdName> _idNames(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map)
        HrDashboardIdName.fromJson(Map<String, dynamic>.from(item)),
  ];
}

List<HrDashboardStringIdName> _stringIdNames(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map)
        HrDashboardStringIdName.fromJson(Map<String, dynamic>.from(item)),
  ];
}

List<HrDashboardEmployeeLookup> _employees(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map)
        HrDashboardEmployeeLookup.fromJson(Map<String, dynamic>.from(item)),
  ];
}

List<HrDashboardPayrollLookup> _payrolls(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map)
        HrDashboardPayrollLookup.fromJson(Map<String, dynamic>.from(item)),
  ];
}

List<HrDashboardMonthLookup> _months(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map)
        HrDashboardMonthLookup.fromJson(Map<String, dynamic>.from(item)),
  ];
}

List<String> _strings(Object? raw) {
  if (raw is! List) return const [];
  return [for (final item in raw) item.toString()];
}

List<int> _ints(Object? raw) {
  if (raw is! List) return const [];
  return [for (final item in raw) _asInt(item)];
}

int _asInt(Object? value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}
