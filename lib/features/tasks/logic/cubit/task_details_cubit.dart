import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_list_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/task_details_state.dart';

class TaskDetailsCubit extends Cubit<TaskDetailsState> {
  TaskDetailsCubit({required TasksListRepository repository})
    : _repository = repository,
      super(const TaskDetailsState());

  final TasksListRepository _repository;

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
}
