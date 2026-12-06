import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_comment.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';

enum TaskDetailsLoadStatus { initial, loading, success, failure }

class TaskDetailsState {
  const TaskDetailsState({
    this.status = TaskDetailsLoadStatus.initial,
    this.detail,
    this.lookup = const TaskProjectFiltersLookup(),
    this.comments = const [],
    this.errorMessage,
  });

  final TaskDetailsLoadStatus status;
  final TaskDashboardWidgetItem? detail;
  final TaskProjectFiltersLookup lookup;
  final List<TaskComment> comments;
  final String? errorMessage;

  BoardTask? get task => detail?.toBoardTask();

  bool get isLoading => status == TaskDetailsLoadStatus.loading;

  bool get hasError => status == TaskDetailsLoadStatus.failure;

  bool get isSuccess => status == TaskDetailsLoadStatus.success;

  TaskDetailsState copyWith({
    TaskDetailsLoadStatus? status,
    TaskDashboardWidgetItem? detail,
    TaskProjectFiltersLookup? lookup,
    List<TaskComment>? comments,
    String? errorMessage,
    bool clearError = false,
    bool clearDetail = false,
  }) {
    return TaskDetailsState(
      status: status ?? this.status,
      detail: clearDetail ? null : (detail ?? this.detail),
      lookup: lookup ?? this.lookup,
      comments: comments ?? this.comments,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
