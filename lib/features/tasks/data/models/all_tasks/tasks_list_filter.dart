/// Query filters for `GET /api/tasks/list` and `GET /api/tasks/all`.
class TasksListFilter {
  const TasksListFilter({
    required this.projectId,
    this.searchText = '',
    this.searchUserId = '',
    this.searchStatusId = '',
    this.searchPriority = '',
    this.searchDateFrom = '',
    this.searchDateTo = '',
    this.parentTasksOnly = false,
  });

  final int projectId;
  final String searchText;
  final String searchUserId;
  final String searchStatusId;
  final String searchPriority;
  final String searchDateFrom;
  final String searchDateTo;
  final bool parentTasksOnly;

  bool get hasSearchCriteria {
    return searchText.trim().isNotEmpty ||
        searchUserId.trim().isNotEmpty ||
        searchStatusId.trim().isNotEmpty ||
        searchPriority.trim().isNotEmpty ||
        searchDateFrom.trim().isNotEmpty ||
        searchDateTo.trim().isNotEmpty ||
        parentTasksOnly;
  }

  Map<String, dynamic> toSearchQueryParameters() {
    final text = searchText.trim();
    final userId = searchUserId.trim();
    final statusId = searchStatusId.trim();
    final priority = searchPriority.trim();
    final dateFrom = searchDateFrom.trim();
    final dateTo = searchDateTo.trim();
    return {
      if (text.isNotEmpty) 'SearchText': text,
      if (userId.isNotEmpty) 'SearchUserId': userId,
      if (statusId.isNotEmpty) 'SearchStatusId': statusId,
      if (priority.isNotEmpty) 'SearchPriority': priority,
      if (dateFrom.isNotEmpty) 'SearchDateFrom': dateFrom,
      if (dateTo.isNotEmpty) 'SearchDateTo': dateTo,
    };
  }

  TasksListFilter copyWith({
    int? projectId,
    String? searchText,
    String? searchUserId,
    String? searchStatusId,
    String? searchPriority,
    String? searchDateFrom,
    String? searchDateTo,
    bool? parentTasksOnly,
  }) {
    return TasksListFilter(
      projectId: projectId ?? this.projectId,
      searchText: searchText ?? this.searchText,
      searchUserId: searchUserId ?? this.searchUserId,
      searchStatusId: searchStatusId ?? this.searchStatusId,
      searchPriority: searchPriority ?? this.searchPriority,
      searchDateFrom: searchDateFrom ?? this.searchDateFrom,
      searchDateTo: searchDateTo ?? this.searchDateTo,
      parentTasksOnly: parentTasksOnly ?? this.parentTasksOnly,
    );
  }
}
