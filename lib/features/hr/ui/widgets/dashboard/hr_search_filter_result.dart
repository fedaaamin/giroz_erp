class HrSearchFilterResult {
  const HrSearchFilterResult({
    this.payrollId,
    this.payrollName,
    this.departmentId,
    this.departmentName,
    this.employeeId,
    this.employeeName,
    this.month,
    this.year,
  });

  final int? payrollId;
  final String? payrollName;
  final int? departmentId;
  final String? departmentName;
  final String? employeeId;
  final String? employeeName;
  final int? month;
  final int? year;
}
