class HrAttendanceFilterResult {
  const HrAttendanceFilterResult({
    required this.employeeQuery,
    this.department,
    this.fromDate,
    this.toDate,
    this.reset = false,
  });

  final String employeeQuery;
  final String? department;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool reset;
}
