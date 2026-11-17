class HrDateRangeFilterResult {
  const HrDateRangeFilterResult({
    required this.id,
    required this.name,
    this.fromDate,
    this.toDate,
  });

  final String id;
  final String name;
  final DateTime? fromDate;
  final DateTime? toDate;
}
