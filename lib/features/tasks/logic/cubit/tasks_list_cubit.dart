import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_list_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_list_state.dart';

class TasksListCubit extends Cubit<TasksListState> {
  TasksListCubit({required TasksListRepository repository})
    : _repository = repository,
      super(const TasksListState());

  final TasksListRepository _repository;

  static const _pageSize = 20;

  Future<void> load(int projectId) async {
    emit(
      state.copyWith(
        status: TasksListStatus.loading,
        projectId: projectId,
        clearError: true,
      ),
    );

    try {
      final page = await _repository.getTasks(
        projectId: projectId,
        pageNumber: 1,
        pageSize: _pageSize,
      );
      if (isClosed) return;

      final tasks = [
        for (final item in page.items) item.toBoardTask(),
      ];

      emit(
        state.copyWith(
          status: TasksListStatus.success,
          tasks: List<BoardTask>.unmodifiable(tasks),
          projectId: projectId,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TasksListStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TasksListStatus.failure,
          errorMessage: 'Failed to load tasks',
        ),
      );
    }
  }

  void clear() {
    emit(const TasksListState());
  }
}
