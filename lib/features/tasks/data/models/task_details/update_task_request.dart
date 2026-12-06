/// Nested subtask body for `POST /api/tasks/with-subs` `SubTasks`.
class UpdateSubTaskRequest {
  const UpdateSubTaskRequest({
    required this.title,
    this.id = 0,
    this.description = '',
    this.type = 0,
    this.priority = 0,
    this.startDate,
    this.dueDate,
    this.timeEstimate = 0,
    this.statusId = 0,
    this.assigneeUserIds = const [],
  });

  final int id;
  final String title;
  final String description;
  final int type;
  final int priority;
  final DateTime? startDate;
  final DateTime? dueDate;
  final int timeEstimate;
  final int statusId;
  final List<String> assigneeUserIds;

  Map<String, dynamic> toJson() {
    final userIds = [
      for (final id in assigneeUserIds)
        if (id.trim().isNotEmpty) id.trim(),
    ];
    return {
      'title': title.trim(),
      'description': description.trim(),
      'priority': priority,
      'statusId': statusId,
      if (dueDate != null) 'dueDate': UpdateTaskRequest.dateAsString(dueDate),
      if (timeEstimate > 0) 'timeEstimate': timeEstimate,
      'assigneeUserIds': userIds,
    };
  }

  /// PascalCase body item for `POST /api/tasks/with-subs`.
  Map<String, dynamic> toWithSubsJson() {
    final userIds = [
      for (final id in assigneeUserIds)
        if (id.trim().isNotEmpty) id.trim(),
    ];
    return {
      'Title': title.trim(),
      'Description': description.trim(),
      'Type': type,
      'Priority': priority,
      'StartDate': UpdateTaskRequest.dateAsUtcString(startDate),
      'DueDate': UpdateTaskRequest.dateAsUtcString(dueDate),
      'TimeEstimate': timeEstimate,
      'StatusId': statusId,
      'AssigneeUserIds': userIds,
    };
  }
}

/// Body for `POST /api/tasks`, `POST /api/tasks/with-subs`, and `PUT /api/tasks/{id}`.
class UpdateTaskRequest {
  const UpdateTaskRequest({
    required this.title,
    this.description = '',
    this.type = 0,
    this.priority = 0,
    this.startDate,
    this.dueDate,
    this.timeEstimate = 0,
    this.projectId = 0,
    this.parentTaskId,
    this.statusId = 0,
    this.assigneeUserIds = const [],
    this.subTasks = const [],
  });

  final String title;
  final String description;
  final int type;
  final int priority;
  final DateTime? startDate;
  final DateTime? dueDate;
  final int timeEstimate;
  final int projectId;

  /// `null` when task is not a subtask.
  final int? parentTaskId;
  final int statusId;
  final List<String> assigneeUserIds;
  final List<UpdateSubTaskRequest> subTasks;

  bool get isMainTask => parentTaskId == null || parentTaskId == 0;

  /// API sample: `2026-11-28T00:00:00` (local, no Z).
  static String? dateAsString(DateTime? date) {
    if (date == null) return null;
    final local = date.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${local.year}-'
        '${two(local.month)}-'
        '${two(local.day)}T'
        '${two(local.hour)}:'
        '${two(local.minute)}:'
        '${two(local.second)}';
  }

  /// with-subs sample: `2026-12-01T09:00:00.000Z` (picked clock, no TZ shift).
  static String? dateAsUtcString(DateTime? date) {
    if (date == null) return null;
    final local = date.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${local.year}-'
        '${two(local.month)}-'
        '${two(local.day)}T'
        '${two(local.hour)}:'
        '${two(local.minute)}:'
        '${two(local.second)}.000Z';
  }

  Map<String, dynamic> toJson() {
    final userIds = [
      for (final id in assigneeUserIds)
        if (id.trim().isNotEmpty) id.trim(),
    ];
    return {
      'title': title.trim(),
      'description': description.trim(),
      'priority': priority,
      'startDate': dateAsString(startDate),
      'dueDate': dateAsString(dueDate),
      'timeEstimate': timeEstimate,
      'projectId': projectId,
      if (parentTaskId != null) 'parentTaskId': parentTaskId,
      'statusId': statusId,
      'assigneeUserIds': userIds,
      'subTasks': [for (final sub in subTasks) sub.toJson()],
    };
  }

  /// PascalCase body for `POST /api/tasks/with-subs` (no ParentTaskId).
  Map<String, dynamic> toWithSubsJson() {
    final userIds = [
      for (final id in assigneeUserIds)
        if (id.trim().isNotEmpty) id.trim(),
    ];
    return {
      'Title': title.trim(),
      'Description': description.trim(),
      'Type': type,
      'Priority': priority,
      'StartDate': dateAsUtcString(startDate),
      'DueDate': dateAsUtcString(dueDate),
      'TimeEstimate': timeEstimate,
      'ProjectId': projectId,
      'StatusId': statusId,
      'AssigneeUserIds': userIds,
      'SubTasks': [for (final sub in subTasks) sub.toWithSubsJson()],
    };
  }

  UpdateTaskRequest copyWith({
    String? title,
    String? description,
    int? type,
    int? priority,
    DateTime? startDate,
    DateTime? dueDate,
    int? timeEstimate,
    int? projectId,
    int? parentTaskId,
    int? statusId,
    List<String>? assigneeUserIds,
    List<UpdateSubTaskRequest>? subTasks,
  }) {
    return UpdateTaskRequest(
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      timeEstimate: timeEstimate ?? this.timeEstimate,
      projectId: projectId ?? this.projectId,
      parentTaskId: parentTaskId ?? this.parentTaskId,
      statusId: statusId ?? this.statusId,
      assigneeUserIds: assigneeUserIds ?? this.assigneeUserIds,
      subTasks: subTasks ?? this.subTasks,
    );
  }
}
