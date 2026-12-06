import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/create_task_project_request.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';

class TasksProjectsRepository {
  TasksProjectsRepository(this._client);

  final ApiClient _client;

  Future<TaskProject> createProject(CreateTaskProjectRequest request) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.tasksProjects,
      data: request.toJson(),
    );
    return hrRequireData(
      res.data,
      TaskProject.fromJson,
      empty: const TaskProject(id: 0, title: ''),
    );
  }

  Future<TaskProject> updateProject({
    required int projectId,
    required CreateTaskProjectRequest request,
  }) async {
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.tasksProjectById(projectId),
      data: request.toJson(),
    );
    return hrRequireData(
      res.data,
      TaskProject.fromJson,
      empty: const TaskProject(id: 0, title: ''),
    );
  }

  Future<void> deleteProject(int projectId) async {
    final res = await _client.delete<Map<String, dynamic>>(
      ApiConfig.tasksProjectById(projectId),
    );
    final body = res.data;
    if (body == null) return;
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(envelope, 'Failed to delete project'),
      );
    }
  }

  Future<PagedTaskProjects> getProjects({
    int pageNumber = 1,
    int pageSize = 20,
    int? parentId,
    String searchQuery = '',
  }) async {
    final queryParameters = <String, dynamic>{
      'PageNumber': pageNumber,
      'PageSize': pageSize,
    };
    if (parentId != null) {
      queryParameters['ParentId'] = parentId;
    }
    final trimmedSearch = searchQuery.trim();
    if (trimmedSearch.isNotEmpty) {
      queryParameters['SearchQuery'] = trimmedSearch;
    }

    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.tasksProjects,
      queryParameters: queryParameters,
    );
    return hrRequireData(
      res.data,
      PagedTaskProjects.fromJson,
      empty: const PagedTaskProjects(),
    );
  }

  Future<TaskProject> getProject(int id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.tasksProjectById(id),
    );
    return hrRequireData(
      res.data,
      TaskProject.fromJson,
      empty: const TaskProject(id: 0, title: ''),
    );
  }

  Future<TaskProjectFiltersLookup> getFiltersLookup() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.tasksProjectsFiltersLookup,
    );
    return hrRequireData(
      res.data,
      TaskProjectFiltersLookup.fromJson,
      empty: const TaskProjectFiltersLookup(),
    );
  }
}
