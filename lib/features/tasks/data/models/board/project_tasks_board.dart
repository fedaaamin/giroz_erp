import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';

/// One status column from `GET /api/tasks?ProjectId=`.
class ProjectTasksBoardColumn {
  const ProjectTasksBoardColumn({
    required this.statusId,
    required this.statusName,
    this.statusNameAr = '',
    this.backGroundColor = '',
    this.fontColor = '',
    this.isStart = false,
    this.isEnd = false,
    this.sortOrder = 0,
    this.tasks = const [],
  });

  final int statusId;
  final String statusName;
  final String statusNameAr;
  final String backGroundColor;
  final String fontColor;
  final bool isStart;
  final bool isEnd;
  final int sortOrder;
  final List<TaskDashboardWidgetItem> tasks;

  factory ProjectTasksBoardColumn.fromJson(Map<String, dynamic> json) {
    final rawTasks = json['Tasks'];
    final tasks = <TaskDashboardWidgetItem>[];
    if (rawTasks is List) {
      for (final entry in rawTasks) {
        if (entry is Map) {
          tasks.add(
            TaskDashboardWidgetItem.fromJson(Map<String, dynamic>.from(entry)),
          );
        }
      }
    }

    return ProjectTasksBoardColumn(
      statusId: _asInt(json['StatusId']),
      statusName: '${json['StatusName'] ?? ''}'.trim(),
      statusNameAr: '${json['StatusNameAr'] ?? ''}'.trim(),
      backGroundColor: '${json['BackGroundColor'] ?? ''}'.trim(),
      fontColor: '${json['FontColor'] ?? ''}'.trim(),
      isStart: _asBool(json['IsStart']),
      isEnd: _asBool(json['IsEnd']),
      sortOrder: _asInt(json['SortOrder']),
      tasks: List.unmodifiable(tasks),
    );
  }

  TaskStatusSummary toStatusSummary() {
    return TaskStatusSummary(
      id: statusId,
      name: statusName,
      nameAr: statusNameAr,
      isStart: isStart,
      isEnd: isEnd,
      backGroundColor: backGroundColor,
      fontColor: fontColor,
      sortOrder: sortOrder,
      tasksCount: tasks.length,
    );
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _asBool(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = value?.toString().trim().toLowerCase();
    return text == 'true' || text == '1';
  }
}

/// Board payload from `GET /api/tasks?ProjectId=`.
class ProjectTasksBoard {
  const ProjectTasksBoard({this.columns = const []});

  final List<ProjectTasksBoardColumn> columns;

  List<TaskStatusSummary> toStatusSummaries() {
    final items = [for (final column in columns) column.toStatusSummary()];
    items.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return List.unmodifiable(items);
  }

  List<BoardTask> toBoardTasks() {
    final columnsSorted = [...columns]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return List.unmodifiable([
      for (final column in columnsSorted)
        for (final task in column.tasks) task.toBoardTask(),
    ]);
  }
}
