import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';

/// `Data` from `GET /api/tasks/dashboard/widgets`.
class TaskDashboardWidgetsData {
  const TaskDashboardWidgetsData({
    this.recent = const [],
    this.opened = const [],
    this.overdue = const [],
  });

  final List<TaskDashboardWidgetItem> recent;
  final List<TaskDashboardWidgetItem> opened;
  final List<TaskDashboardWidgetItem> overdue;

  factory TaskDashboardWidgetsData.fromJson(Map<String, dynamic> json) {
    return TaskDashboardWidgetsData(
      recent: _parseList(json['Recent']),
      opened: _parseList(json['Opened']),
      overdue: _parseList(json['Overdue']),
    );
  }

  static List<TaskDashboardWidgetItem> _parseList(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map)
          TaskDashboardWidgetItem.fromJson(Map<String, dynamic>.from(entry)),
    ];
  }
}
