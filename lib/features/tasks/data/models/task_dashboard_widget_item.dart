import 'package:giroz_erp/features/tasks/data/models/board_task.dart';

/// Task row from dashboard widget endpoints (recent / opened / overdue).
class TaskDashboardWidgetItem {
  const TaskDashboardWidgetItem({
    required this.id,
    required this.title,
    this.description = '',
    this.type = 0,
    this.priority = 0,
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
    this.subTaskCount = 0,
  });

  final int id;
  final String title;
  final String description;
  final int type;
  final int priority;
  final DateTime? startDate;
  final DateTime? dueDate;
  final int timeEstimate;
  final int trackedTime;
  final int projectId;
  final int parentTaskId;
  final int statusId;
  final String statusName;
  final String statusBackGroundColor;
  final String statusFontColor;
  final List<String> assignees;
  final int subTaskCount;

  factory TaskDashboardWidgetItem.fromJson(Map<String, dynamic> json) {
    return TaskDashboardWidgetItem(
      id: _asInt(json['Id']),
      title: '${json['Title'] ?? ''}'.trim(),
      description: '${json['Description'] ?? ''}'.trim(),
      type: _asInt(json['Type']),
      priority: _asInt(json['Priority']),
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
      subTaskCount: _asInt(json['SubTaskCount']),
    );
  }

  BoardTask toBoardTask() {
    final due = dueDate;
    final dueLabel = due == null
        ? ''
        : '${due.day.toString().padLeft(2, '0')}-'
              '${due.month.toString().padLeft(2, '0')}-'
              '${due.year}';

    return BoardTask(
      id: '$id',
      title: title,
      description: description,
      status: _mapStatus(statusName),
      dueDate: dueLabel.isEmpty ? '—' : dueLabel,
      dueAt: due,
      priority: _mapPriority(priority),
      assignees: assignees,
      projectId: projectId == 0 ? null : projectId,
    );
  }

  static TaskBoardStatus _mapStatus(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('complete') ||
        lower.contains('done') ||
        lower.contains('closed')) {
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

  static String _mapPriority(int value) {
    return switch (value) {
      1 => 'Low',
      2 => 'Medium',
      3 => 'High',
      4 => 'Urgent',
      _ => 'Medium',
    };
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
}
