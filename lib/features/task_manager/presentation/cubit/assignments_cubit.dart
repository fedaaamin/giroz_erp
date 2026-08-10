import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/assignment.dart';
import 'package:giroz_erp/features/task_manager/domain/usecases/task_manager_usecases.dart';

class AssignmentsCubit extends Cubit<ListViewState<Assignment>> {
  AssignmentsCubit({
    required GetAssignments getAssignments,
    required AddAssignment addAssignment,
    required UpdateAssignment updateAssignment,
  })  : _getAssignments = getAssignments,
        _addAssignment = addAssignment,
        _updateAssignment = updateAssignment,
        super(const ListViewState<Assignment>());

  final GetAssignments _getAssignments;
  final AddAssignment _addAssignment;
  final UpdateAssignment _updateAssignment;

  static const statuses = ['Active', 'Closed'];

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _getAssignments();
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
          errorMessage: 'Failed to load assignments',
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

  Future<void> add(Assignment assignment) async {
    final created = await _addAssignment(assignment);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  Future<void> update(Assignment assignment) async {
    final updated = await _updateAssignment(assignment);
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

  List<Assignment> _applyFilters(
    List<Assignment> source,
    String query,
    String? status,
  ) {
    final q = query.trim().toLowerCase();
    return source.where((item) {
      final matchesStatus = status == null || item.status == status;
      final matchesQuery = q.isEmpty ||
          item.taskTitle.toLowerCase().contains(q) ||
          item.assignee.toLowerCase().contains(q) ||
          item.role.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList(growable: false);
  }
}
