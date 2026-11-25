import 'package:dio/dio.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';
import 'package:giroz_erp/features/tasks/data/models/paged_tasks_list.dart';
import 'package:giroz_erp/features/tasks/data/models/task_dashboard_widget_item.dart';

class TasksListRepository {
  TasksListRepository(this._client);

  final ApiClient _client;

  Future<PagedTasksList> getTasks({
    required int projectId,
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.tasksList,
      queryParameters: {
        'ProjectId': projectId,
        'PageNumber': pageNumber,
        'PageSize': pageSize,
      },
    );
    return hrRequireData(
      res.data,
      PagedTasksList.fromJson,
      empty: const PagedTasksList(),
    );
  }

  Future<TaskDashboardWidgetItem> getTask(int id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.taskById(id),
    );
    return hrRequireData(
      res.data,
      TaskDashboardWidgetItem.fromDataJson,
      empty: const TaskDashboardWidgetItem(id: 0, title: ''),
    );
  }

  Future<void> uploadTaskAttachment({
    required int taskId,
    required String fileName,
    required List<int> bytes,
  }) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
    });
    await _client.post<Map<String, dynamic>>(
      ApiConfig.taskAttachments(taskId),
      data: form,
    );
  }
}
