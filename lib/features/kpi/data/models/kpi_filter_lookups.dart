import 'package:giroz_erp/features/hr/data/models/hr_dashboard_filter_lookups.dart';

class KpiFilterCycleLookup {
  const KpiFilterCycleLookup({
    required this.id,
    required this.name,
    this.startDate,
    this.endDate,
  });

  final String id;
  final String name;
  final DateTime? startDate;
  final DateTime? endDate;

  factory KpiFilterCycleLookup.fromJson(Map<String, dynamic> json) {
    return KpiFilterCycleLookup(
      id: '${json['Id'] ?? ''}'.trim(),
      name: '${json['Name'] ?? ''}'.trim(),
      startDate: _asDate(json['StartDate']),
      endDate: _asDate(json['EndDate']),
    );
  }
}

class KpiFilterLookups {
  const KpiFilterLookups({
    this.employees = const [],
    this.statuses = const [],
    this.cycles = const [],
  });

  final List<HrDashboardEmployeeLookup> employees;
  final List<HrDashboardIdName> statuses;
  final List<KpiFilterCycleLookup> cycles;

  factory KpiFilterLookups.fromJson(Map<String, dynamic> json) {
    return KpiFilterLookups(
      employees: _employees(json['Employees']),
      statuses: _statuses(json['Statuses']),
      cycles: _cycles(json['Cycles']),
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

List<HrDashboardIdName> _statuses(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map)
        HrDashboardIdName.fromJson(Map<String, dynamic>.from(item)),
  ];
}

List<KpiFilterCycleLookup> _cycles(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map)
        KpiFilterCycleLookup.fromJson(Map<String, dynamic>.from(item)),
  ];
}

DateTime? _asDate(Object? value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}
