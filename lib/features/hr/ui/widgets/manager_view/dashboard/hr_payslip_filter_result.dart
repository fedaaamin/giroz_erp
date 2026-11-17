class HrPayslipFilterResult {
  const HrPayslipFilterResult({
    this.dateRangeTypeId,
    this.dateRangeTypeName,
    this.employeeId,
    this.employeeName,
    this.fromDate,
    this.toDate,
  });

  final String? dateRangeTypeId;
  final String? dateRangeTypeName;
  final String? employeeId;
  final String? employeeName;
  final DateTime? fromDate;
  final DateTime? toDate;
}
