class HrAttendanceFilterResult {
  const HrAttendanceFilterResult({
    this.departmentId,
    this.employeeId,
    this.fromDate,
    this.toDate,
    this.reset = false,
  });

  final int? departmentId;
  final String? employeeId;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool reset;
}
