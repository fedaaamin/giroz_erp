/// POST body for `/api/tasks/dashboard/status-data`.
class TaskStatusDataFilter {
  const TaskStatusDataFilter({
    required this.projectId,
    this.statusSelected = const [],
    this.usersSelected = const [],
    this.fromDate = '',
    this.toDate = '',
  });

  final int projectId;
  final List<int> statusSelected;
  final List<String> usersSelected;
  final String fromDate;
  final String toDate;

  /// Omit empty dates / users / statuses so API gets only chosen filters.
  Map<String, dynamic> toJson() {
    return {
      'ProjectId': projectId,
      if (statusSelected.isNotEmpty) 'StatusSelected': statusSelected,
      if (usersSelected.isNotEmpty) 'UsersSelected': usersSelected,
      if (fromDate.isNotEmpty) 'FromDate': fromDate,
      if (toDate.isNotEmpty) 'ToDate': toDate,
    };
  }

  TaskStatusDataFilter copyWith({
    int? projectId,
    List<int>? statusSelected,
    List<String>? usersSelected,
    String? fromDate,
    String? toDate,
  }) {
    return TaskStatusDataFilter(
      projectId: projectId ?? this.projectId,
      statusSelected: statusSelected ?? this.statusSelected,
      usersSelected: usersSelected ?? this.usersSelected,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
    );
  }
}
