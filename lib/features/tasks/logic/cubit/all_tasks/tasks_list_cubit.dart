import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/all_tasks/paged_tasks_list.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';
import 'package:giroz_erp/features/tasks/data/models/all_tasks/tasks_list_filter.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/update_task_request.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_dashboard_repository.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_list_repository.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_projects_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/all_tasks/tasks_list_state.dart';

class TasksListCubit extends Cubit<TasksListState> {
  TasksListCubit({
    required TasksListRepository repository,
    required TasksProjectsRepository projectsRepository,
    required TasksDashboardRepository dashboardRepository,
  }) : _repository = repository,
       _projectsRepository = projectsRepository,
       _dashboardRepository = dashboardRepository,
       super(const TasksListState());

  final TasksListRepository _repository;
  final TasksProjectsRepository _projectsRepository;
  final TasksDashboardRepository _dashboardRepository;

  static const _pageSize = 20;
  static const _calendarPageSize = 100;
  static const _calendarMaxPages = 50;

  bool get isGlobalAllMode {
    final projectId = state.projectId ?? state.filter.projectId;
    return projectId == 0;
  }

  Future<void> load(int projectId) async {
    final nextFilter = TasksListFilter(projectId: projectId);
    _emitLoading(filter: nextFilter, projectId: projectId);

    try {
      final statusesFuture = _fetchStatuses(projectId: projectId);
      final page = await _fetchPage(filter: nextFilter, pageNumber: 1);
      final statuses = await statusesFuture;
      if (isClosed) return;
      _emitPageSuccess(
        page: page,
        projectId: projectId,
        filter: nextFilter,
        append: false,
        statuses: statuses,
      );
    } on ApiException catch (error) {
      _emitFailure(error.message);
    } catch (_) {
      _emitFailure('Failed to load tasks');
    }
  }

  /// Project kanban — `GET /api/tasks?ProjectId=`.
  Future<void> loadProjectBoard(int projectId) async {
    final nextFilter = TasksListFilter(projectId: projectId);
    _emitLoading(filter: nextFilter, projectId: projectId);

    try {
      final board = await _repository.getProjectBoard(projectId);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TasksListStatus.success,
          tasks: board.toBoardTasks(),
          statuses: board.toStatusSummaries(),
          projectId: projectId,
          filter: nextFilter,
          pageNumber: 1,
          hasNextPage: false,
          isLoadingMore: false,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      _emitFailure(error.message);
    } catch (_) {
      _emitFailure('Failed to load project board');
    }
  }

  /// Global All Tasks — `GET /api/tasks/all`.
  Future<void> loadAll() async {
    const nextFilter = TasksListFilter(projectId: 0);
    _emitLoading(filter: nextFilter, clearProjectId: true);

    try {
      final statusesFuture = _fetchStatuses();
      final page = await _fetchPage(filter: nextFilter, pageNumber: 1);
      final statuses = await statusesFuture;
      if (isClosed) return;
      _emitPageSuccess(
        page: page,
        projectId: null,
        filter: nextFilter,
        append: false,
        statuses: statuses,
      );
    } on ApiException catch (error) {
      _emitFailure(error.message);
    } catch (_) {
      _emitFailure('Failed to load tasks');
    }
  }

  /// Project calendar — `GET /api/tasks/calendar?ProjectId=`.
  Future<void> loadProjectCalendar(int projectId) async {
    final nextFilter = TasksListFilter(projectId: projectId);
    _emitLoading(filter: nextFilter, projectId: projectId);

    try {
      final statusesFuture = _fetchStatuses(projectId: projectId);
      final items = await _repository.getProjectCalendar(projectId);
      final statuses = await statusesFuture;
      if (isClosed) return;
      final statusNameById = {
        for (final status in statuses) status.id: status.name,
      };
      emit(
        state.copyWith(
          status: TasksListStatus.success,
          tasks: List.unmodifiable([
            for (final item in items)
              item.toBoardTask(
                statusName: statusNameById[item.statusId] ?? '',
              ),
          ]),
          statuses: statuses,
          projectId: projectId,
          filter: nextFilter,
          pageNumber: 1,
          hasNextPage: false,
          isLoadingMore: false,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      _emitFailure(error.message);
    } catch (_) {
      _emitFailure('Failed to load calendar');
    }
  }

  /// Calendar — fetch every page of `GET /api/tasks/all` (or project list).
  Future<void> loadAllPagesForCalendar({int? projectId}) async {
    final project = projectId ?? state.projectId;
    final nextFilter = project == null || project == 0
        ? const TasksListFilter(projectId: 0)
        : TasksListFilter(projectId: project);
    final global = nextFilter.projectId == 0;
    _emitLoading(filter: nextFilter, clearProjectId: global);

    try {
      final statusesFuture = _fetchStatuses(
        projectId: global ? null : nextFilter.projectId,
      );
      final collected = <BoardTask>[];
      var pageNumber = 1;
      var lastPageNumber = 1;

      while (pageNumber <= _calendarMaxPages) {
        final page = await _fetchPage(
          filter: nextFilter,
          pageNumber: pageNumber,
          pageSize: _calendarPageSize,
        );
        if (isClosed) return;
        collected.addAll([
          for (final item in page.items) item.toBoardTask(),
        ]);
        lastPageNumber = page.pageNumber;
        if (!page.hasNextPage || page.items.isEmpty) break;
        pageNumber += 1;
      }

      final statuses = await statusesFuture;
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TasksListStatus.success,
          tasks: List.unmodifiable(collected),
          statuses: statuses,
          projectId: global ? null : nextFilter.projectId,
          clearProjectId: global,
          filter: nextFilter,
          pageNumber: lastPageNumber,
          hasNextPage: false,
          isLoadingMore: false,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      _emitFailure(error.message);
    } catch (_) {
      _emitFailure('Failed to load tasks');
    }
  }

  /// Fetch `filters-lookup` once when user opens All Tasks filter.
  Future<void> loadFiltersLookup() async {
    if (_hasLookupOptions(state.lookup)) return;
    try {
      final lookup = await _projectsRepository.getFiltersLookup();
      if (isClosed) return;
      emit(state.copyWith(lookup: lookup));
    } catch (_) {
      if (isClosed) return;
    }
  }

  bool _hasLookupOptions(TaskProjectFiltersLookup lookup) {
    return lookup.statuses.isNotEmpty ||
        lookup.users.isNotEmpty ||
        lookup.priorities.isNotEmpty;
  }

  Future<void> applyFilter(TasksListFilter filter) async {
    final global = isGlobalAllMode;
    final next = global
        ? filter.copyWith(projectId: 0)
        : filter.copyWith(projectId: state.projectId ?? filter.projectId);
    _emitLoading(
      filter: next,
      projectId: global ? null : next.projectId,
      clearProjectId: global,
    );

    try {
      final statusesFuture = _fetchStatuses(
        projectId: global ? null : next.projectId,
      );
      final page = await _fetchPage(filter: next, pageNumber: 1);
      final statuses = await statusesFuture;
      if (isClosed) return;
      _emitPageSuccess(
        page: page,
        projectId: global ? null : next.projectId,
        filter: next,
        append: false,
        statuses: statuses,
      );
    } on ApiException catch (error) {
      _emitFailure(error.message);
    } catch (_) {
      _emitFailure('Failed to load tasks');
    }
  }

  Future<void> loadMore() async {
    if (!state.hasNextPage || state.isLoadingMore || state.isLoading) return;

    final nextPage = state.pageNumber + 1;
    emit(state.copyWith(isLoadingMore: true, clearError: true));

    try {
      final page = await _fetchPage(
        filter: state.filter,
        pageNumber: nextPage,
      );
      if (isClosed) return;
      _emitPageSuccess(
        page: page,
        projectId: state.projectId,
        filter: state.filter,
        append: true,
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoadingMore: false,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoadingMore: false,
          errorMessage: 'Failed to load more tasks',
        ),
      );
    }
  }

  Future<BoardTask> createTask(UpdateTaskRequest request) async {
    final created = request.isMainTask
        ? await _repository.createTaskWithSubs(request)
        : await _repository.createTask(request);
    final fallback = BoardTask(
      id: created.id == 0 ? '0' : '${created.id}',
      title: request.title,
      description: request.description,
      status: TaskBoardStatus.todo,
      dueDate: '—',
      dueAt: request.dueDate,
      startAt: request.startDate,
      projectId: request.projectId == 0 ? null : request.projectId,
      statusId: request.statusId,
    );
    if (isClosed) {
      return created.id == 0 ? fallback : created.toBoardTask();
    }
    await reload();
    return created.id == 0 ? fallback : created.toBoardTask();
  }

  Future<void> deleteTask(int taskId) async {
    await _repository.deleteTask(taskId);
    if (isClosed) return;
    await reload();
  }

  /// One-shot task detail for assignee hydrate (no list reload).
  Future<TaskDashboardWidgetItem?> fetchTask(int id) async {
    try {
      final detail = await _repository.getTask(id);
      if (detail.id == 0) return null;
      return detail;
    } catch (_) {
      return null;
    }
  }

  /// PATCH `/api/tasks/{id}/assignees` then update local list row.
  Future<void> updateAssignees({
    required int taskId,
    required List<String> assigneeUserIds,
    List<String> assigneeNames = const [],
  }) async {
    await _repository.updateTaskAssignees(
      taskId: taskId,
      assigneeUserIds: assigneeUserIds,
    );
    if (isClosed) return;
    final id = '$taskId';
    emit(
      state.copyWith(
        tasks: List.unmodifiable([
          for (final task in state.tasks)
            if (task.id == id)
              task.copyWith(
                assigneeUserIds: assigneeUserIds,
                assignees: assigneeNames.isNotEmpty
                    ? assigneeNames
                    : task.assignees,
              )
            else
              task,
        ]),
        clearError: true,
      ),
    );
  }

  /// One-shot statuses for change-status picker.
  Future<List<TaskStatusSummary>> fetchStatuses({int? projectId}) async {
    final items = await _fetchStatuses(projectId: projectId);
    if (isClosed) return items;
    if (items.isNotEmpty) {
      emit(state.copyWith(statuses: List.unmodifiable(items)));
    }
    return items;
  }

  /// PATCH `/api/tasks/status`.
  Future<void> updateStatus({
    required int taskId,
    required TaskStatusSummary status,
  }) async {
    await _repository.updateTaskStatus(
      taskId: taskId,
      statusId: status.id,
    );
  }

  /// Re-request current list (keeps active Search* filter).
  Future<void> reload() async {
    if (isGlobalAllMode) {
      await applyFilter(state.filter.copyWith(projectId: 0));
      return;
    }
    final projectId = state.projectId ?? state.filter.projectId;
    if (projectId == 0) return;
    await applyFilter(state.filter.copyWith(projectId: projectId));
  }

  void clear() {
    emit(const TasksListState());
  }

  /// Local board move — no API call.
  void applyLocalStatus(String taskId, TaskBoardStatus status) {
    emit(
      state.copyWith(
        tasks: List.unmodifiable([
          for (final task in state.tasks)
            if (task.id == taskId) task.copyWith(status: status) else task,
        ]),
      ),
    );
  }

  /// Local board drop onto API status strip.
  void applyLocalStatusSummary(String taskId, TaskStatusSummary status) {
    final mapped = TaskDashboardWidgetItem.mapStatus(status.name);
    var previousStatusId = 0;
    for (final task in state.tasks) {
      if (task.id != taskId) continue;
      previousStatusId = task.statusId;
      break;
    }

    emit(
      state.copyWith(
        tasks: List.unmodifiable([
          for (final task in state.tasks)
            if (task.id == taskId)
              task.copyWith(
                status: mapped,
                statusId: status.id,
                statusName: status.name,
                statusBackGroundColor: status.backGroundColor,
                statusFontColor: status.fontColor,
              )
            else
              task,
        ]),
        statuses: _adjustedStatusCounts(
          statuses: state.statuses,
          fromStatusId: previousStatusId,
          toStatusId: status.id,
        ),
        clearError: true,
      ),
    );
  }

  List<TaskStatusSummary> _adjustedStatusCounts({
    required List<TaskStatusSummary> statuses,
    required int fromStatusId,
    required int toStatusId,
  }) {
    if (statuses.isEmpty || fromStatusId == toStatusId) return statuses;
    return List.unmodifiable([
      for (final item in statuses)
        if (item.id == fromStatusId)
          item.copyWith(
            tasksCount: item.tasksCount > 0 ? item.tasksCount - 1 : 0,
          )
        else if (item.id == toStatusId)
          item.copyWith(tasksCount: item.tasksCount + 1)
        else
          item,
    ]);
  }

  Future<PagedTasksList> _fetchPage({
    required TasksListFilter filter,
    required int pageNumber,
    int? pageSize,
  }) {
    final size = pageSize ?? _pageSize;
    if (isGlobalAllMode || filter.projectId == 0) {
      return _repository.getAllTasks(
        filter: filter,
        pageNumber: pageNumber,
        pageSize: size,
      );
    }
    return _repository.getTasks(
      filter: filter,
      pageNumber: pageNumber,
      pageSize: size,
    );
  }

  /// Status chips: project board counts when scoped, else global statuses.
  Future<List<TaskStatusSummary>> _fetchStatuses({int? projectId}) async {
    try {
      if (projectId != null && projectId != 0) {
        final board = await _repository.getProjectBoard(projectId);
        return board.toStatusSummaries();
      }
      final page = await _dashboardRepository.getStatuses(pageSize: 50);
      final items = [...page.items]
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return List.unmodifiable(items);
    } catch (_) {
      return state.statuses;
    }
  }

  void _emitLoading({
    required TasksListFilter filter,
    int? projectId,
    bool clearProjectId = false,
  }) {
    emit(
      state.copyWith(
        status: TasksListStatus.loading,
        projectId: projectId,
        filter: filter,
        pageNumber: 1,
        hasNextPage: false,
        isLoadingMore: false,
        clearProjectId: clearProjectId,
        clearError: true,
      ),
    );
  }

  void _emitPageSuccess({
    required PagedTasksList page,
    required int? projectId,
    required TasksListFilter filter,
    required bool append,
    List<TaskStatusSummary>? statuses,
  }) {
    final mapped = [for (final item in page.items) item.toBoardTask()];
    final tasks = append
        ? List<BoardTask>.unmodifiable([...state.tasks, ...mapped])
        : List<BoardTask>.unmodifiable(mapped);

    emit(
      state.copyWith(
        status: TasksListStatus.success,
        tasks: tasks,
        statuses: statuses,
        projectId: projectId,
        clearProjectId: projectId == null,
        filter: filter,
        pageNumber: page.pageNumber,
        hasNextPage: page.hasNextPage,
        isLoadingMore: false,
        clearError: true,
      ),
    );
  }

  void _emitFailure(String message) {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: TasksListStatus.failure,
        isLoadingMore: false,
        errorMessage: message,
      ),
    );
  }
}
