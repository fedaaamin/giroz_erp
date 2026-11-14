class HrEmployeeFilterResult {
  const HrEmployeeFilterResult({
    required this.query,
    this.departmentId,
    this.positionId,
    this.reset = false,
  });

  final String query;
  final int? departmentId;
  final int? positionId;
  final bool reset;
}
