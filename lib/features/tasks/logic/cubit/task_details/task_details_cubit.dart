import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/update_task_request.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_list_repository.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_projects_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/task_details/task_details_state.dart';

class TaskDetailsCubit extends Cubit<TaskDetailsState> {
  TaskDetailsCubit({
    required TasksListRepository repository,
    required TasksProjectsRepository projectsRepository,
  }) : _repository = repository,
       _projectsRepository = projectsRepository,
       super(const TaskDetailsState());

  final TasksListRepository _repository;
  final TasksProjectsRepository _projectsRepository;

  /// Fetch `filters-lookup` once when user taps edit.
  Future<void> loadLookup() async {
    if (_hasLookupOptions(state.lookup)) return;
    try {
      final lookup = await _projectsRepository.getFiltersLookup();
      if (isClosed) return;
      emit(state.copyWith(lookup: lookup, clearError: true));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(lookup: const TaskProjectFiltersLookup()));
    }
  }

  /// Project status scope for nested subtask create. Null on failure.
  Future<({List<int> statusIds, int? startStatusId})?> fetchProjectStatusScope(
    int projectId,
  ) async {
    try {
      final project = await _projectsRepository.getProject(projectId);
      if (project.id == 0) return null;
      return (
        statusIds: project.statusesIds,
        startStatusId: project.startStatusId,
      );
    } catch (_) {
      return null;
    }
  }

  bool _hasLookupOptions(TaskProjectFiltersLookup lookup) {
    return lookup.statuses.isNotEmpty ||
        lookup.users.isNotEmpty ||
        lookup.priorities.isNotEmpty;
  }

  Future<void> load(int taskId) async {
    emit(
      state.copyWith(
        status: TaskDetailsLoadStatus.loading,
        clearError: true,
      ),
    );

    try {
      final detail = await _repository.getTask(taskId);
      if (isClosed) return;
      if (detail.id == 0) {
        emit(
          state.copyWith(
            status: TaskDetailsLoadStatus.failure,
            errorMessage: 'Task not found',
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: TaskDetailsLoadStatus.success,
          detail: detail,
          clearError: true,
        ),
      );
      await loadComments(taskId);
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TaskDetailsLoadStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TaskDetailsLoadStatus.failure,
          errorMessage: 'Failed to load task details',
        ),
      );
    }
  }

  Future<void> loadComments(int taskId) async {
    try {
      final page = await _repository.getTaskComments(taskId: taskId);
      if (isClosed) return;
      emit(state.copyWith(comments: page.items));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(comments: const []));
    }
  }

  Future<void> addComment({
    required int taskId,
    required String commentText,
  }) async {
    await _repository.addTaskComment(
      taskId: taskId,
      commentText: commentText,
    );
    await loadComments(taskId);
  }

  Future<void> updateComment({
    required int taskId,
    required int commentId,
    required String commentText,
  }) async {
    await _repository.updateTaskComment(
      taskId: taskId,
      commentId: commentId,
      commentText: commentText,
    );
    await loadComments(taskId);
  }

  Future<void> deleteComment({
    required int taskId,
    required int commentId,
  }) async {
    await _repository.deleteTaskComment(
      taskId: taskId,
      commentId: commentId,
    );
    await loadComments(taskId);
  }

  Future<void> addCommentReply({
    required int taskId,
    required int commentId,
    required String replyText,
  }) async {
    await _repository.addTaskCommentReply(
      taskId: taskId,
      commentId: commentId,
      replyText: replyText,
    );
    await loadComments(taskId);
  }

  Future<void> updateCommentReply({
    required int taskId,
    required int replyId,
    required String replyText,
  }) async {
    await _repository.updateTaskCommentReply(
      taskId: taskId,
      replyId: replyId,
      replyText: replyText,
    );
    await loadComments(taskId);
  }

  Future<void> deleteCommentReply({
    required int taskId,
    required int replyId,
  }) async {
    await _repository.deleteTaskCommentReply(
      taskId: taskId,
      replyId: replyId,
    );
    await loadComments(taskId);
  }

  Future<TaskDashboardWidgetItem> updateTask({
    required int taskId,
    required UpdateTaskRequest request,
  }) async {
    final updated = await _repository.updateTask(
      taskId: taskId,
      request: request,
    );
    if (isClosed) return updated;
    if (updated.id != 0) {
      emit(
        state.copyWith(
          status: TaskDetailsLoadStatus.success,
          detail: updated,
          clearError: true,
        ),
      );
      return updated;
    }
    final detail = await _repository.getTask(taskId);
    if (isClosed) return detail;
    emit(
      state.copyWith(
        status: TaskDetailsLoadStatus.success,
        detail: detail,
        clearError: true,
      ),
    );
    return detail;
  }

  /// Upload file then refresh task detail without full-page loading.
  Future<void> uploadAttachment({
    required int taskId,
    required String fileName,
    required List<int> bytes,
  }) async {
    await _repository.uploadTaskAttachment(
      taskId: taskId,
      fileName: fileName,
      bytes: bytes,
    );
    final detail = await _repository.getTask(taskId);
    if (isClosed) return;
    emit(
      state.copyWith(
        status: TaskDetailsLoadStatus.success,
        detail: detail,
        clearError: true,
      ),
    );
  }

  /// Create subtask then refresh parent detail without full-page loading.
  Future<void> createSubtask({
    required int parentTaskId,
    required UpdateTaskRequest request,
  }) async {
    await _repository.createTask(request);
    final detail = await _repository.getTask(parentTaskId);
    if (isClosed) return;
    emit(
      state.copyWith(
        status: TaskDetailsLoadStatus.success,
        detail: detail,
        clearError: true,
      ),
    );
  }

  Future<void> deleteTask(int taskId) async {
    await _repository.deleteTask(taskId);
  }
}
