import 'package:giroz_erp/features/tasks/data/models/board_task.dart';

enum TasksListStatus { initial, loading, success, failure }

class TasksListState {
  const TasksListState({
    this.status = TasksListStatus.initial,
    this.tasks = const [],
    this.projectId,
    this.errorMessage,
  });

  final TasksListStatus status;
  final List<BoardTask> tasks;
  final int? projectId;
  final String? errorMessage;

  bool get isLoading => status == TasksListStatus.loading;

  bool get hasError => status == TasksListStatus.failure;

  TasksListState copyWith({
    TasksListStatus? status,
    List<BoardTask>? tasks,
    int? projectId,
    String? errorMessage,
    bool clearError = false,
    bool clearProjectId = false,
  }) {
    return TasksListState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      projectId: clearProjectId ? null : (projectId ?? this.projectId),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
