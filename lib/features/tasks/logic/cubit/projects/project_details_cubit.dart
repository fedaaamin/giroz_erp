import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_projects_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/project_details_state.dart';

class ProjectDetailsCubit extends Cubit<ProjectDetailsState> {
  ProjectDetailsCubit({required TasksProjectsRepository repository})
    : _repository = repository,
      super(const ProjectDetailsState());

  final TasksProjectsRepository _repository;

  Future<void> load(int projectId) async {
    emit(
      state.copyWith(status: ProjectDetailsStatus.loading, clearError: true),
    );

    try {
      final results = await Future.wait([
        _repository.getProject(projectId),
        _repository.getFiltersLookup(),
      ]);
      if (isClosed) return;

      final project = results[0] as TaskProject;
      final lookup = results[1] as TaskProjectFiltersLookup;
      final statusById = _mapByValue(lookup.statuses);
      final departmentById = _mapByValue(lookup.departments);
      final userById = _mapByValue(lookup.users);

      emit(
        state.copyWith(
          status: ProjectDetailsStatus.success,
          project: project,
          startStatusLabel: _resolveStatusLabel(
            apiName: project.startStatusName,
            statusId: project.startStatusId,
            statusById: statusById,
          ),
          endStatusLabel: _resolveStatusLabel(
            apiName: project.endStatusName,
            statusId: project.endStatusId,
            statusById: statusById,
          ),
          statusLabels: _labelsForIds(project.statusesIds, statusById),
          departmentLabels: _labelsForIds(
            project.departmentIds,
            departmentById,
          ),
          userLabels: _labelsForStringIds(project.userIds, userById),
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectDetailsStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProjectDetailsStatus.failure,
          errorMessage: 'Failed to load project details',
        ),
      );
    }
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
