class TeamRequestsFilterResult {
  const TeamRequestsFilterResult({
    this.employeeId,
    this.requestTypeId,
    this.statusId,
    this.reset = false,
  });

  final String? employeeId;
  final int? requestTypeId;
  final int? statusId;
  final bool reset;
}
