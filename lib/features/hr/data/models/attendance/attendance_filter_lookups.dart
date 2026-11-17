import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';

class AttendanceFilterLookups {
  const AttendanceFilterLookups({
    this.departments = const [],
    this.employees = const [],
  });

  final List<HrDashboardIdName> departments;
  final List<HrDashboardEmployeeLookup> employees;

  factory AttendanceFilterLookups.fromJson(Map<String, dynamic> json) {
    return AttendanceFilterLookups(
      departments: _departments(json['Departments']),
      employees: _employees(json['Employees']),
    );
  }
}

List<HrDashboardIdName> _departments(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map)
        HrDashboardIdName.fromJson(Map<String, dynamic>.from(item)),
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
