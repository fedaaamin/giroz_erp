import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_by_user.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_filter.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_item.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_dashboard_repository.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_projects_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/project_home_state.dart';

class ProjectHomeCubit extends Cubit<ProjectHomeState> {
  ProjectHomeCubit({
    required TasksProjectsRepository projectsRepository,
    required TasksDashboardRepository dashboardRepository,
  }) : _projectsRepository = projectsRepository,
       _dashboardRepository = dashboardRepository,
       super(const ProjectHomeState());

  final TasksProjectsRepository _projectsRepository;
  final TasksDashboardRepository _dashboardRepository;

  Future<void> load(int projectId) async {
    final filter = _defaultFilter(projectId);
    emit(
      state.copyWith(
        status: ProjectHomeStatus.loading,
        statusFilter: filter,
        byUsersFilter: filter,
        clearError: true,
      ),
    );

    try {
      final projectFuture = _projectsRepository.getProject(projectId);
      final statusFuture = _dashboardRepository.getStatusData(filter);
      final byUsersFuture = _dashboardRepository.getStatusDataByUsers(filter);

      final TaskProject project = await projectFuture;
      final List<TaskStatusDataItem> statusData = await statusFuture;
      final List<TaskStatusDataByUser> statusDataByUsers = await byUsersFuture;
      if (isClosed) return;

      emit(
        state.copyWith(
          status: ProjectHomeStatus.success,
          project: project,
          statusFilter: filter,
          byUsersFilter: filter,
          statusData: statusData,
          statusDataByUsers: statusDataByUsers,
          startStatusLabel: project.startStatusName?.trim() ?? '',
          endStatusLabel: project.endStatusName?.trim() ?? '',
          statusLabels: const [],
          departmentLabels: const [],
          userLabels: const [],
          statusDataLoading: false,
          byUsersLoading: false,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectHomeStatus.failure,
          errorMessage: error.message,
          statusDataLoading: false,
          byUsersLoading: false,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectHomeStatus.failure,
          errorMessage: 'Failed to load project home',
          statusDataLoading: false,
          byUsersLoading: false,
        ),
      );
    }
  }

  /// Fetch `filters-lookup` only when user opens a home filter sheet.
  Future<void> loadFiltersLookup() async {
    if (_hasLookupOptions(state.lookup)) return;
    try {
      final lookup = await _projectsRepository.getFiltersLookup();
      if (isClosed) return;
      final project = state.project;
      final statusById = _mapByValue(lookup.statuses);
      final departmentById = _mapByValue(lookup.departments);
      final userById = _mapByValue(lookup.users);
      emit(
        state.copyWith(
          lookup: lookup,
          startStatusLabel: project == null
              ? state.startStatusLabel
              : _resolveStatusLabel(
                  apiName: project.startStatusName,
                  statusId: project.startStatusId,
                  statusById: statusById,
                ),
          endStatusLabel: project == null
              ? state.endStatusLabel
              : _resolveStatusLabel(
                  apiName: project.endStatusName,
                  statusId: project.endStatusId,
                  statusById: statusById,
                ),
          statusLabels: project == null
              ? state.statusLabels
              : _labelsForIds(project.statusesIds, statusById),
          departmentLabels: project == null
              ? state.departmentLabels
              : _labelsForIds(project.departmentIds, departmentById),
          userLabels: project == null
              ? state.userLabels
              : _labelsForStringIds(project.userIds, userById),
        ),
      );
    } catch (_) {
      if (isClosed) return;
    }
  }

  bool _hasLookupOptions(TaskProjectFiltersLookup lookup) {
    return lookup.statuses.isNotEmpty ||
        lookup.users.isNotEmpty ||
        lookup.priorities.isNotEmpty ||
        lookup.departments.isNotEmpty;
  }

  Future<void> applyStatusFilter(TaskStatusDataFilter filter) async {
    final next = filter.copyWith(projectId: state.projectId);
    emit(
      state.copyWith(
        statusFilter: next,
        statusDataLoading: true,
        clearError: true,
      ),
    );

    try {
      final statusData = await _dashboardRepository.getStatusData(next);
      if (isClosed) return;
      emit(
        state.copyWith(
          statusData: statusData,
          statusDataLoading: false,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          statusDataLoading: false,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          statusDataLoading: false,
          errorMessage: 'Failed to load status data',
        ),
      );
    }
  }

  Future<void> applyByUsersFilter(TaskStatusDataFilter filter) async {
    final next = filter.copyWith(projectId: state.projectId);
    emit(
      state.copyWith(
        byUsersFilter: next,
        byUsersLoading: true,
        clearError: true,
      ),
    );

    try {
      final statusDataByUsers =
          await _dashboardRepository.getStatusDataByUsers(next);
      if (isClosed) return;
      emit(
        state.copyWith(
          statusDataByUsers: statusDataByUsers,
          byUsersLoading: false,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(byUsersLoading: false, errorMessage: error.message),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          byUsersLoading: false,
          errorMessage: 'Failed to load status by users',
        ),
      );
    }
  }

  TaskStatusDataFilter _defaultFilter(int projectId) {
    return TaskStatusDataFilter(projectId: projectId);
  }

  Map<String, String> _mapByValue(List<TaskProjectLookupOption> options) {
    return {
      for (final option in options)
        if (option.value.isNotEmpty) option.value: option.text,
    };
  }

  String _resolveStatusLabel({
    required String? apiName,
    required int? statusId,
    required Map<String, String> statusById,
  }) {
    if (apiName != null && apiName.isNotEmpty) return apiName;
    if (statusId == null) return '';
    return statusById['$statusId'] ?? '';
  }

  List<String> _labelsForIds(List<int> ids, Map<String, String> byId) {
    return [
      for (final id in ids)
        if ((byId['$id'] ?? '').isNotEmpty) byId['$id']!,
    ];
  }

  List<String> _labelsForStringIds(List<String> ids, Map<String, String> byId) {
    return [
      for (final id in ids)
        if ((byId[id] ?? '').isNotEmpty) byId[id]!,
    ];
  }
}
