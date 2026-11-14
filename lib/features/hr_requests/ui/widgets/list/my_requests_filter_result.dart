class MyRequestsFilterResult {
  const MyRequestsFilterResult({
    this.fromDate,
    this.requestTypeId,
    this.statusId,
    this.reset = false,
  });

  final DateTime? fromDate;
  final int? requestTypeId;
  final int? statusId;
  final bool reset;
}
