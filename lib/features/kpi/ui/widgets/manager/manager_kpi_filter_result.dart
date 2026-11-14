class ManagerKpiFilterResult {
  const ManagerKpiFilterResult({
    required this.query,
    this.employeeId,
    this.statusId,
    this.cycleId,
    this.reset = false,
  });

  final String query;
  final String? employeeId;
  final int? statusId;
  final String? cycleId;
  final bool reset;
}
