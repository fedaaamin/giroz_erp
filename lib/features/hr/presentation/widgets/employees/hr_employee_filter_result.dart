class HrEmployeeFilterResult {
  const HrEmployeeFilterResult({
    required this.query,
    this.department,
    this.position,
    this.contractType,
    required this.showTerminated,
    this.reset = false,
  });

  final String query;
  final String? department;
  final String? position;
  final String? contractType;
  final bool showTerminated;
  final bool reset;
}
