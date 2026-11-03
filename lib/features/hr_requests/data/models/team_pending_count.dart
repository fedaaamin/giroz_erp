class TeamPendingCount {
  const TeamPendingCount({
    this.pendingManagerApprovalCount = 0,
    this.pendingHrApprovalCount = 0,
    this.totalPendingCount = 0,
  });

  final int pendingManagerApprovalCount;
  final int pendingHrApprovalCount;
  final int totalPendingCount;

  factory TeamPendingCount.fromJson(Map<String, dynamic> json) {
    return TeamPendingCount(
      pendingManagerApprovalCount: _asInt(json['PendingManagerApprovalCount']),
      pendingHrApprovalCount: _asInt(json['PendingHrApprovalCount']),
      totalPendingCount: _asInt(json['TotalPendingCount']),
    );
  }
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
