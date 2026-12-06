import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';
import 'package:giroz_erp/features/tasks/data/models/all_tasks/tasks_list_filter.dart';

enum TasksListStatus { initial, loading, success, failure }

class TasksListState {
  const TasksListState({
    this.status = TasksListStatus.initial,
    this.tasks = const [],
    this.statuses = const [],
    this.projectId,
    this.lookup = const TaskProjectFiltersLookup(),
    this.filter = const TasksListFilter(projectId: 0),
    this.pageNumber = 1,
    this.hasNextPage = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final TasksListStatus status;
  final List<BoardTask> tasks;
  /// From `GET /api/tasks/statuses` — stable chip counts (not page slice).
  final List<TaskStatusSummary> statuses;
  final int? projectId;
  final TaskProjectFiltersLookup lookup;
  final TasksListFilter filter;
  final int pageNumber;
  final bool hasNextPage;
  final bool isLoadingMore;
  final String? errorMessage;

  bool get isLoading => status == TasksListStatus.loading;

  bool get hasError => status == TasksListStatus.failure;

  int get statusesTotalCount {
    var total = 0;
    for (final item in statuses) {
      total += item.tasksCount;
    }
    return total;
  }

  TasksListState copyWith({
    TasksListStatus? status,
    List<BoardTask>? tasks,
    List<TaskStatusSummary>? statuses,
    int? projectId,
    TaskProjectFiltersLookup? lookup,
    TasksListFilter? filter,
    int? pageNumber,
    bool? hasNextPage,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
    bool clearProjectId = false,
  }) {
    return TasksListState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      statuses: statuses ?? this.statuses,
      projectId: clearProjectId ? null : (projectId ?? this.projectId),
      lookup: lookup ?? this.lookup,
      filter: filter ?? this.filter,
      pageNumber: pageNumber ?? this.pageNumber,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
