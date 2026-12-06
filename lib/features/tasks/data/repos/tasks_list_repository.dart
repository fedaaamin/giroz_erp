import 'package:dio/dio.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';
import 'package:giroz_erp/core/networking/api_response.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/paged_task_comments.dart';
import 'package:giroz_erp/features/tasks/data/models/all_tasks/paged_tasks_list.dart';
import 'package:giroz_erp/features/tasks/data/models/board/project_tasks_board.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_calendar_item.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_tracked_time_result.dart';
import 'package:giroz_erp/features/tasks/data/models/all_tasks/tasks_list_filter.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/update_task_request.dart';

class TasksListRepository {
  TasksListRepository(this._client);

  final ApiClient _client;

  Future<PagedTasksList> getTasks({
    required TasksListFilter filter,
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.tasksList,
      queryParameters: {
        'ProjectId': filter.projectId,
        'PageNumber': pageNumber,
        'PageSize': pageSize,
        ...filter.toSearchQueryParameters(),
      },
    );
    return hrRequireData(
      res.data,
      PagedTasksList.fromJson,
      empty: const PagedTasksList(),
    );
  }

  /// Global All Tasks — `GET /api/tasks/all` (no ProjectId).
  Future<PagedTasksList> getAllTasks({
    required TasksListFilter filter,
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.tasksAll,
      queryParameters: {
        'ParentTasksOnly': filter.parentTasksOnly,
        'PageNumber': pageNumber,
        'PageSize': pageSize,
        ...filter.toSearchQueryParameters(),
      },
    );
    return hrRequireData(
      res.data,
      PagedTasksList.fromJson,
      empty: const PagedTasksList(),
    );
  }

  /// Project kanban board — `GET /api/tasks?ProjectId=`.
  Future<ProjectTasksBoard> getProjectBoard(int projectId) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.tasks,
      queryParameters: {'ProjectId': projectId},
    );
    final body = res.data;
    if (body == null) return const ProjectTasksBoard();

    final envelope = ApiEnvelope.unwrapNestedResult(body);
    final parsed = ApiResponse.fromJson(envelope, (raw) {
      if (raw is! List) return const ProjectTasksBoard();
      final columns = <ProjectTasksBoardColumn>[];
      for (final entry in raw) {
        if (entry is Map) {
          columns.add(
            ProjectTasksBoardColumn.fromJson(Map<String, dynamic>.from(entry)),
          );
        }
      }
      return ProjectTasksBoard(columns: List.unmodifiable(columns));
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data ?? const ProjectTasksBoard();
  }

  /// Project calendar — `GET /api/tasks/calendar?ProjectId=`.
  Future<List<TaskCalendarItem>> getProjectCalendar(int projectId) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.tasksCalendar,
      queryParameters: {'ProjectId': projectId},
    );
    final body = res.data;
    if (body == null) return const [];

    final envelope = ApiEnvelope.unwrapNestedResult(body);
    final parsed = ApiResponse.fromJson(envelope, (raw) {
      if (raw is! List) return const <TaskCalendarItem>[];
      return [
        for (final entry in raw)
          if (entry is Map)
            TaskCalendarItem.fromJson(Map<String, dynamic>.from(entry)),
      ];
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return List.unmodifiable(parsed.data ?? const <TaskCalendarItem>[]);
  }

  Future<TaskDashboardWidgetItem> createTask(UpdateTaskRequest request) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.tasks,
      data: request.toJson(),
    );
    return hrRequireData(
      res.data,
      TaskDashboardWidgetItem.fromDataJson,
      empty: const TaskDashboardWidgetItem(id: 0, title: ''),
    );
  }

  /// POST `/api/tasks/with-subs` — main task + nested `SubTasks`.
  Future<TaskDashboardWidgetItem> createTaskWithSubs(
    UpdateTaskRequest request,
  ) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.tasksWithSubs,
      data: request.toWithSubsJson(),
    );
    return hrRequireData(
      res.data,
      TaskDashboardWidgetItem.fromDataJson,
      empty: const TaskDashboardWidgetItem(id: 0, title: ''),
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

  Future<PagedTaskComments> getTaskComments({
    required int taskId,
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.taskComments(taskId),
      queryParameters: {
        'PageNumber': pageNumber,
        'PageSize': pageSize,
      },
    );
    return hrRequireData(
      res.data,
      PagedTaskComments.fromJson,
      empty: const PagedTaskComments(),
    );
  }

  Future<void> addTaskComment({
    required int taskId,
    required String commentText,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.taskComments(taskId),
      data: {'CommentText': commentText},
    );
    _requireVoidSuccess(res.data, 'Failed to add comment');
  }

  Future<void> updateTaskComment({
    required int taskId,
    required int commentId,
    required String commentText,
  }) async {
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.taskCommentById(taskId, commentId),
      data: {'CommentText': commentText},
    );
    _requireVoidSuccess(res.data, 'Failed to update comment');
  }

  Future<void> deleteTaskComment({
    required int taskId,
    required int commentId,
  }) async {
    final res = await _client.delete<Map<String, dynamic>>(
      ApiConfig.taskCommentById(taskId, commentId),
    );
    _requireVoidSuccess(res.data, 'Failed to delete comment');
  }

  Future<void> addTaskCommentReply({
    required int taskId,
    required int commentId,
    required String replyText,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.taskCommentReplies(taskId, commentId),
      data: {'ReplyText': replyText},
    );
    _requireVoidSuccess(res.data, 'Failed to add reply');
  }

  Future<void> updateTaskCommentReply({
    required int taskId,
    required int replyId,
    required String replyText,
  }) async {
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.taskCommentReplyById(taskId, replyId),
      data: {'ReplyText': replyText},
    );
    _requireVoidSuccess(res.data, 'Failed to update reply');
  }

  Future<void> deleteTaskCommentReply({
    required int taskId,
    required int replyId,
  }) async {
    final res = await _client.delete<Map<String, dynamic>>(
      ApiConfig.taskCommentReplyById(taskId, replyId),
    );
    _requireVoidSuccess(res.data, 'Failed to delete reply');
  }

  void _requireVoidSuccess(Map<String, dynamic>? body, String fallback) {
    if (body == null) return;
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(message: ApiEnvelope.messageOf(envelope, fallback));
    }
  }

  Future<TaskDashboardWidgetItem> updateTask({
    required int taskId,
    required UpdateTaskRequest request,
  }) async {
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.taskById(taskId),
      data: request.toJson(),
    );
    return hrRequireData(
      res.data,
      TaskDashboardWidgetItem.fromDataJson,
      empty: const TaskDashboardWidgetItem(id: 0, title: ''),
    );
  }

  /// PATCH `/api/tasks/{id}/assignees`.
  Future<void> updateTaskAssignees({
    required int taskId,
    required List<String> assigneeUserIds,
  }) async {
    final userIds = [
      for (final id in assigneeUserIds)
        if (id.trim().isNotEmpty) id.trim(),
    ];
    final res = await _client.patch<Map<String, dynamic>>(
      ApiConfig.taskAssignees(taskId),
      data: {'UserIds': userIds},
    );
    _requireVoidSuccess(res.data, 'Failed to update assignees');
  }

  /// PATCH `/api/tasks/status`.
  Future<void> updateTaskStatus({
    required int taskId,
    required int statusId,
  }) async {
    final res = await _client.patch<Map<String, dynamic>>(
      ApiConfig.tasksStatus,
      data: {'TaskId': taskId, 'StatusId': statusId},
    );
    _requireVoidSuccess(res.data, 'Failed to update status');
  }

  /// PATCH tracked seconds for this session. Returns new total `TrackedTime`.
  Future<int> updateTrackedTime({
    required int taskId,
    required int timeSeconds,
  }) async {
    final res = await _client.patch<Map<String, dynamic>>(
      ApiConfig.taskTrackedTime(taskId),
      data: {'Time': timeSeconds},
    );
    final result = hrRequireData(
      res.data,
      TaskTrackedTimeResult.fromJson,
      empty: const TaskTrackedTimeResult(trackedTime: 0),
    );
    return result.trackedTime;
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

  Future<void> deleteTask(int taskId) async {
    final res = await _client.delete<Map<String, dynamic>>(
      ApiConfig.taskById(taskId),
    );
    _requireVoidSuccess(res.data, 'Failed to delete task');
  }
}
