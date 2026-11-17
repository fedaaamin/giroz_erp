import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';

class RequestsFilterLookups {
  const RequestsFilterLookups({
    this.employees = const [],
    this.requestTypes = const [],
    this.statuses = const [],
  });

  final List<HrDashboardEmployeeLookup> employees;
  final List<HrDashboardIdName> requestTypes;
  final List<HrDashboardIdName> statuses;

  factory RequestsFilterLookups.fromJson(Map<String, dynamic> json) {
    return RequestsFilterLookups(
      employees: _employees(json['Employees']),
      requestTypes: _idNameList(json['RequestTypes']),
      statuses: _idNameList(json['Statuses']),
    );
  }
}

List<HrDashboardEmployeeLookup> _employees(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map)
        HrDashboardEmployeeLookup.fromJson(Map<String, dynamic>.from(item)),
  ];
}

List<HrDashboardIdName> _idNameList(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map)
        HrDashboardIdName.fromJson(Map<String, dynamic>.from(item)),
  ];
}
