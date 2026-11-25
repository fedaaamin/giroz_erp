import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/task_dashboard_widget_item.dart';

enum TaskDetailsLoadStatus { initial, loading, success, failure }

class TaskDetailsState {
  const TaskDetailsState({
    this.status = TaskDetailsLoadStatus.initial,
    this.detail,
    this.errorMessage,
  });

  final TaskDetailsLoadStatus status;
  final TaskDashboardWidgetItem? detail;
  final String? errorMessage;

  BoardTask? get task => detail?.toBoardTask();

  bool get isLoading => status == TaskDetailsLoadStatus.loading;

  bool get hasError => status == TaskDetailsLoadStatus.failure;

  bool get isSuccess => status == TaskDetailsLoadStatus.success;

  TaskDetailsState copyWith({
    TaskDetailsLoadStatus? status,
    TaskDashboardWidgetItem? detail,
    String? errorMessage,
    bool clearError = false,
    bool clearDetail = false,
  }) {
    return TaskDetailsState(
      status: status ?? this.status,
      detail: clearDetail ? null : (detail ?? this.detail),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
