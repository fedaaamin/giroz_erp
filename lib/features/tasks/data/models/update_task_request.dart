/// Nested subtask body for `POST /api/tasks` `subTasks`.
class UpdateSubTaskRequest {
  const UpdateSubTaskRequest({
    required this.title,
    this.description = '',
    this.priority = 0,
    this.projectId = 0,
    this.statusId = 0,
    this.dueDate,
    this.timeEstimate = 0,
    this.assigneeUserIds = const [],
  });

  final String title;
  final String description;
  final int priority;
  final int projectId;
  final int statusId;
  final DateTime? dueDate;
  final int timeEstimate;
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
      'projectId': projectId,
      'statusId': statusId,
      if (dueDate != null) 'dueDate': UpdateTaskRequest.dateAsString(dueDate),
      if (timeEstimate > 0) 'timeEstimate': timeEstimate,
      'assigneeUserIds': userIds,
    };
  }
}

/// Body for `POST /api/tasks` and `PUT /api/tasks/{id}`.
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
}
