import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_activity_log.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_attachment.dart';

/// Task row from dashboard / list / details endpoints.
class TaskDashboardWidgetItem {
  const TaskDashboardWidgetItem({
    required this.id,
    required this.title,
    this.description = '',
    this.type = 0,
    this.priority = 0,
    this.priorityName = '',
    this.startDate,
    this.dueDate,
    this.timeEstimate = 0,
    this.trackedTime = 0,
    this.projectId = 0,
    this.parentTaskId = 0,
    this.statusId = 0,
    this.statusName = '',
    this.statusBackGroundColor = '',
    this.statusFontColor = '',
    this.assignees = const [],
    this.assigneeUserIds = const [],
    this.subTaskCount = 0,
    this.commentsCount = 0,
    this.projectTitle = '',
    this.canAddSub = true,
    this.subTasks = const [],
    this.attachments = const [],
    this.activityLogs = const [],
  });

  final int id;
  final String title;
  final String description;
  final int type;
  final int priority;
  final String priorityName;
  final DateTime? startDate;
  final DateTime? dueDate;
  final int timeEstimate;
  /// API `TrackedTime` in seconds.
  final int trackedTime;
  final int projectId;
  final int parentTaskId;
  final int statusId;
  final String statusName;
  final String statusBackGroundColor;
  final String statusFontColor;
  final List<String> assignees;
  final List<String> assigneeUserIds;
  final int subTaskCount;
  final int commentsCount;
  /// API `ProjectTitle` when present (e.g. `/api/tasks/all`).
  final String projectTitle;
  /// API `CanAddSub` — show add subtask + subtask cards when true.
  final bool canAddSub;
  final List<TaskDashboardWidgetItem> subTasks;
  final List<TaskAttachment> attachments;
  final List<TaskActivityLog> activityLogs;

  factory TaskDashboardWidgetItem.fromJson(Map<String, dynamic> json) {
    return TaskDashboardWidgetItem(
      id: _asInt(json['Id']),
      title: '${json['Title'] ?? ''}'.trim(),
      description: '${json['Description'] ?? ''}'.trim(),
      type: _asInt(json['Type']),
      priority: _asInt(json['Priority']),
      priorityName: '${json['PriorityName'] ?? ''}'.trim(),
      startDate: _asDate(json['StartDate']),
      dueDate: _asDate(json['DueDate']),
      timeEstimate: _asInt(json['TimeEstimate']),
      trackedTime: _asInt(json['TrackedTime']),
      projectId: _asInt(json['ProjectId']),
      parentTaskId: _asInt(json['ParentTaskId']),
      statusId: _asInt(json['StatusId']),
      statusName: '${json['StatusName'] ?? ''}'.trim(),
      statusBackGroundColor: '${json['StatusBackGroundColor'] ?? ''}'.trim(),
      statusFontColor: '${json['StatusFontColor'] ?? ''}'.trim(),
      assignees: _assigneeNames(json['Assignees']),
      assigneeUserIds: _assigneeUserIds(json['Assignees']),
      subTaskCount: _asInt(json['SubTaskCount']),
      commentsCount: _asInt(json['CommentsCount']),
      projectTitle: '${json['ProjectTitle'] ?? ''}'.trim(),
      canAddSub: jsonAt(json, 'CanAddSub') == null
          ? true
          : jsonFlag(jsonAt(json, 'CanAddSub')),
      subTasks: _nestedTasks(json['SubTasks']),
      attachments: _attachments(json['Attachments']),
      activityLogs: _activityLogs(json['ActivityLogs']),
    );
  }

  /// `Data` may be the task map or a paged `{ Items: [...] }` wrapper.
  factory TaskDashboardWidgetItem.fromDataJson(Map<String, dynamic> json) {
    final items = json['Items'];
    if (items is List && items.isNotEmpty && items.first is Map) {
      return TaskDashboardWidgetItem.fromJson(
        Map<String, dynamic>.from(items.first as Map),
      );
    }
    return TaskDashboardWidgetItem.fromJson(json);
  }

  BoardTask toBoardTask() {
    final due = dueDate;
    final start = startDate;
    final dueLabel = _formatDueLabel(due);
    final startLabel = _formatDueLabel(start);

    return BoardTask(
      id: '$id',
      title: title,
      description: description,
      status: mapStatus(statusName),
      dueDate: dueLabel.isEmpty ? '—' : dueLabel,
      dueAt: due,
      startDate: startLabel,
      startAt: start,
      priority: priorityName.isNotEmpty
          ? priorityName
          : mapPriority(priority),
      assignees: assignees,
      assigneeUserIds: assigneeUserIds,
      projectId: projectId == 0 ? null : projectId,
      projectTitle: projectTitle,
      statusId: statusId,
      statusBackGroundColor: statusBackGroundColor,
      statusFontColor: statusFontColor,
      statusName: statusName,
      subTaskCount: subTaskCount,
      commentsCount: commentsCount,
      canAddSub: canAddSub,
      subtasks: [
        for (final sub in subTasks)
          TaskSubItem(
            id: '${sub.id}',
            title: sub.title,
            description: sub.description,
            status: mapStatus(sub.statusName),
            priority: sub.priorityName.isNotEmpty
                ? sub.priorityName
                : mapPriority(sub.priority),
            date: _formatDueLabel(sub.dueDate),
          ),
      ],
    );
  }

  static String _formatDueLabel(DateTime? due) {
    if (due == null) return '';
    return '${due.day.toString().padLeft(2, '0')}-'
        '${due.month.toString().padLeft(2, '0')}-'
        '${due.year}';
  }

  static TaskBoardStatus mapStatus(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('complete') ||
        lower.contains('done') ||
        lower.contains('closed') ||
        lower.contains('cancel')) {
      return TaskBoardStatus.complete;
    }
    if (lower.contains('progress') || lower.contains('active')) {
      return TaskBoardStatus.inProgress;
    }
    if (lower.contains('pending') || lower.contains('hold')) {
      return TaskBoardStatus.pending;
    }
    return TaskBoardStatus.todo;
  }

  static String mapPriority(int value) {
    return switch (value) {
      1 => 'Low',
      2 => 'Medium',
      3 => 'High',
      4 => 'Urgent',
      _ => 'Medium',
    };
  }

  static String detailsStatusValue(String statusName) {
    return switch (mapStatus(statusName)) {
      TaskBoardStatus.todo => 'TODO',
      TaskBoardStatus.inProgress => 'IN PROGRESS',
      TaskBoardStatus.pending => 'PENDING',
      TaskBoardStatus.complete => 'DONE',
    };
  }

  static String? detailsPriorityValue(String priorityName, int priority) {
    final name = priorityName.isNotEmpty ? priorityName : mapPriority(priority);
    if (name == 'Urgent') return 'High';
    if (name == 'Low' || name == 'Medium' || name == 'High') return name;
    return 'Medium';
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _asDate(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static List<String> _assigneeNames(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map) '${entry['UserName'] ?? ''}'.trim(),
    ].where((name) => name.isNotEmpty).toList(growable: false);
  }

  static List<String> _assigneeUserIds(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map) '${entry['UserId'] ?? ''}'.trim(),
    ].where((id) => id.isNotEmpty).toList(growable: false);
  }

  static List<TaskDashboardWidgetItem> _nestedTasks(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map)
          TaskDashboardWidgetItem.fromJson(Map<String, dynamic>.from(entry)),
    ];
  }

  static List<TaskAttachment> _attachments(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map)
          TaskAttachment.fromJson(Map<String, dynamic>.from(entry)),
    ]
        .where(
          (item) =>
              item.displayName.isNotEmpty || item.preferredPath.isNotEmpty,
        )
        .toList(growable: false);
  }

  static List<TaskActivityLog> _activityLogs(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map)
          TaskActivityLog.fromJson(Map<String, dynamic>.from(entry)),
    ];
  }
}
