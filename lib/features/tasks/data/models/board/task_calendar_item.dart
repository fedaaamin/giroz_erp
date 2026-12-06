 import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';

/// Row from `GET /api/tasks/calendar?ProjectId=`.
class TaskCalendarItem {
  const TaskCalendarItem({
    required this.id,
    required this.title,
    this.start,
    this.end,
    this.color = '',
    this.statusId = 0,
    this.priority = 0,
    this.priorityName = '',
  });

  final int id;
  final String title;
  final DateTime? start;
  final DateTime? end;
  final String color;
  final int statusId;
  final int priority;
  final String priorityName;

  factory TaskCalendarItem.fromJson(Map<String, dynamic> json) {
    return TaskCalendarItem(
      id: _asInt(json['Id']),
      title: '${json['Title'] ?? ''}'.trim(),
      start: _asDateTime(json['Start']),
      end: _asDateTime(json['End']),
      color: '${json['Color'] ?? ''}'.trim(),
      statusId: _asInt(json['StatusId']),
      priority: _asInt(json['Priority']),
      priorityName: '${json['PriorityName'] ?? ''}'.trim(),
    );
  }

  /// Calendar day: prefer `Start`, else `End`.
  BoardTask toBoardTask({String statusName = ''}) {
    final startAt = start ?? end;
    final dueAt = end;
    final resolvedName = statusName.trim();
    return BoardTask(
      id: '$id',
      title: title,
      description: '',
      status: TaskDashboardWidgetItem.mapStatus(resolvedName),
      dueDate: _formatLabel(dueAt),
      dueAt: dueAt,
      startDate: _formatLabel(startAt),
      startAt: startAt,
      priority: priorityName.isNotEmpty
          ? priorityName
          : TaskDashboardWidgetItem.mapPriority(priority),
      statusId: statusId,
      statusName: resolvedName,
      statusBackGroundColor: color,
    );
  }

  static String _formatLabel(DateTime? value) {
    if (value == null) return '';
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    return '$day-$month-${value.year}';
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _asDateTime(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return DateTime.tryParse(text);
  }
}
