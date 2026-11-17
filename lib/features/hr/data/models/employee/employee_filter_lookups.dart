import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';

class EmployeeFilterLookups {
  const EmployeeFilterLookups({
    this.departments = const [],
    this.positions = const [],
  });

  final List<HrDashboardIdName> departments;
  final List<HrDashboardIdName> positions;

  factory EmployeeFilterLookups.fromJson(Map<String, dynamic> json) {
    return EmployeeFilterLookups(
      departments: _idNameList(json['Departments']),
      positions: _idNameList(json['Positions']),
    );
  }
}

List<HrDashboardIdName> _idNameList(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map)
        HrDashboardIdName.fromJson(Map<String, dynamic>.from(item)),
  ];
}
