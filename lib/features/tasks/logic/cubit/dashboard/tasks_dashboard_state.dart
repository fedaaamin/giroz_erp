import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';

enum TasksDashboardStatus { initial, loading, ready, failure }

class TasksDashboardState {
  const TasksDashboardState({
    this.status = TasksDashboardStatus.initial,
    this.widgetCount = 5,
    this.statuses = const [],
    this.recent = const [],
    this.opened = const [],
    this.overdue = const [],
    this.errorMessage,
  });

  final TasksDashboardStatus status;
  final int widgetCount;
  final List<TaskStatusSummary> statuses;
  final List<TaskDashboardWidgetItem> recent;
  final List<TaskDashboardWidgetItem> opened;
  final List<TaskDashboardWidgetItem> overdue;
  final String? errorMessage;

  bool get isLoading => status == TasksDashboardStatus.loading;

  bool get hasError => status == TasksDashboardStatus.failure;

  List<TaskStatusSummary> get statusesSorted {
    final copy = [...statuses];
    copy.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return copy;
  }

  TasksDashboardState copyWith({
    TasksDashboardStatus? status,
    int? widgetCount,
    List<TaskStatusSummary>? statuses,
    List<TaskDashboardWidgetItem>? recent,
    List<TaskDashboardWidgetItem>? opened,
    List<TaskDashboardWidgetItem>? overdue,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TasksDashboardState(
      status: status ?? this.status,
      widgetCount: widgetCount ?? this.widgetCount,
      statuses: statuses ?? this.statuses,
      recent: recent ?? this.recent,
      opened: opened ?? this.opened,
      overdue: overdue ?? this.overdue,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
