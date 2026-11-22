import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project.dart';

class TasksProjectsRepository {
  TasksProjectsRepository(this._client);

  final ApiClient _client;

  Future<PagedTaskProjects> getProjects({
    int pageNumber = 1,
    int pageSize = 20,
    int? parentId,
  }) async {
    final queryParameters = <String, dynamic>{
      'PageNumber': pageNumber,
      'PageSize': pageSize,
    };
    if (parentId != null) {
      queryParameters['ParentId'] = parentId;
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
}
