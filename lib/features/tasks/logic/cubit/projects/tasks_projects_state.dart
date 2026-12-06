import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';

enum TasksProjectsStatus { initial, loading, ready, failure }

class TasksProjectsState {
  const TasksProjectsState({
    this.status = TasksProjectsStatus.initial,
    this.items = const [],
    this.pageNumber = 1,
    this.hasNextPage = false,
    this.loadingMore = false,
    this.searchQuery = '',
    this.errorMessage,
  });

  final TasksProjectsStatus status;
  final List<TaskProject> items;
  final int pageNumber;
  final bool hasNextPage;
  final bool loadingMore;
  final String searchQuery;
  final String? errorMessage;

  bool get isLoading => status == TasksProjectsStatus.loading;

  bool get hasError => status == TasksProjectsStatus.failure;

  bool get isSearching => searchQuery.trim().isNotEmpty;

  List<TaskProject> get roots =>
      items.where((project) => project.isRoot).toList(growable: false);

  /// Roots normally; full page results while SearchQuery is active.
  List<TaskProject> get visibleProjects =>
      isSearching ? items : roots;

  List<TaskProject> childrenOf(int parentId) => items
      .where((project) => project.parentProjectId == parentId)
      .toList(growable: false);

  TasksProjectsState copyWith({
    TasksProjectsStatus? status,
    List<TaskProject>? items,
    int? pageNumber,
    bool? hasNextPage,
    bool? loadingMore,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TasksProjectsState(
      status: status ?? this.status,
      items: items ?? this.items,
      pageNumber: pageNumber ?? this.pageNumber,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      loadingMore: loadingMore ?? this.loadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
