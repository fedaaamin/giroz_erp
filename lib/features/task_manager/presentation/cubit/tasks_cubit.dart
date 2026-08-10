import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/task_item.dart';
import 'package:giroz_erp/features/task_manager/domain/usecases/task_manager_usecases.dart';

class TasksCubit extends Cubit<ListViewState<TaskItem>> {
  TasksCubit({
    required GetTasks getTasks,
    required AddTask addTask,
    required UpdateTask updateTask,
  })  : _getTasks = getTasks,
        _addTask = addTask,
        _updateTask = updateTask,
        super(const ListViewState<TaskItem>());

  final GetTasks _getTasks;
  final AddTask _addTask;
  final UpdateTask _updateTask;

  static const statuses = ['Open', 'In Progress', 'Completed', 'Cancelled'];

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _getTasks();
      emit(
        state.copyWith(
          status: ListStatus.success,
          items: items,
          visibleItems: _applyFilters(items, state.query, state.statusFilter),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: 'Failed to load tasks',
        ),
      );
    }
  }

  void search(String query) {
    emit(
      state.copyWith(
        query: query,
        visibleItems: _applyFilters(state.items, query, state.statusFilter),
      ),
    );
  }

  void filterByStatus(String? status) {
    emit(
      state.copyWith(
        statusFilter: status,
        clearStatusFilter: status == null,
        visibleItems: _applyFilters(state.items, state.query, status),
      ),
    );
  }

  Future<void> add(TaskItem task) async {
    final created = await _addTask(task);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  Future<void> update(TaskItem task) async {
    final updated = await _updateTask(task);
    final items = state.items
        .map((e) => e.id == updated.id ? updated : e)
        .toList(growable: false);
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  List<TaskItem> _applyFilters(
    List<TaskItem> source,
    String query,
    String? status,
  ) {
    final q = query.trim().toLowerCase();
    return source.where((item) {
      final matchesStatus = status == null || item.status == status;
      final matchesQuery = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.projectName.toLowerCase().contains(q) ||
          item.assignee.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList(growable: false);
  }
}
