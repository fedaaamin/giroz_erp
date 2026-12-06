import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widgets_data.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_by_user.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_filter.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_item.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';

class TasksDashboardRepository {
  TasksDashboardRepository(this._client);

  final ApiClient _client;

  Future<PagedTaskStatusSummaries> getStatuses({
    int pageNumber = 1,
    int pageSize = 50,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.tasksStatuses,
      queryParameters: {'PageNumber': pageNumber, 'PageSize': pageSize},
    );
    return hrRequireData(
      res.data,
      PagedTaskStatusSummaries.fromJson,
      empty: const PagedTaskStatusSummaries(),
    );
  }

  Future<TaskDashboardWidgetsData> getWidgets({int count = 5}) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.tasksDashboardWidgets,
      queryParameters: {'count': count},
    );
    return hrRequireData(
      res.data,
      TaskDashboardWidgetsData.fromJson,
      empty: const TaskDashboardWidgetsData(),
    );
  }

  Future<List<TaskStatusDataItem>> getStatusData(
    TaskStatusDataFilter filter,
  ) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.tasksDashboardStatusData,
      data: filter.toJson(),
    );
    return _parseStatusDataList(res.data);
  }

  Future<List<TaskStatusDataByUser>> getStatusDataByUsers(
    TaskStatusDataFilter filter,
  ) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.tasksDashboardStatusDataByUsers,
      data: filter.toJson(),
    );
    final body = res.data;
    if (body == null) return const [];

    final envelope = ApiEnvelope.unwrapNestedResult(body);
    final parsed = ApiResponse.fromJson(envelope, (raw) {
      if (raw is! List) return const <TaskStatusDataByUser>[];
      return [
        for (final entry in raw)
          if (entry is Map)
            TaskStatusDataByUser.fromJson(Map<String, dynamic>.from(entry)),
      ];
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return List.unmodifiable(parsed.data ?? const <TaskStatusDataByUser>[]);
  }

  List<TaskStatusDataItem> _parseStatusDataList(Map<String, dynamic>? body) {
    if (body == null) return const [];

    final envelope = ApiEnvelope.unwrapNestedResult(body);
    final parsed = ApiResponse.fromJson(envelope, (raw) {
      if (raw is! List) return const <TaskStatusDataItem>[];
      return [
        for (final entry in raw)
          if (entry is Map)
            TaskStatusDataItem.fromJson(Map<String, dynamic>.from(entry)),
      ];
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return List.unmodifiable(parsed.data ?? const <TaskStatusDataItem>[]);
  }
}
