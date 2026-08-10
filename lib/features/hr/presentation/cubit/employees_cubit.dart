import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/domain/usecases/hr_usecases.dart';

class EmployeesCubit extends Cubit<ListViewState<Employee>> {
  EmployeesCubit({
    required GetEmployees getEmployees,
    required AddEmployee addEmployee,
    required UpdateEmployee updateEmployee,
  })  : _getEmployees = getEmployees,
        _addEmployee = addEmployee,
        _updateEmployee = updateEmployee,
        super(const ListViewState<Employee>());

  final GetEmployees _getEmployees;
  final AddEmployee _addEmployee;
  final UpdateEmployee _updateEmployee;

  static const statuses = ['Active', 'On Leave', 'Inactive'];

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _getEmployees();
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
          errorMessage: 'Failed to load employees',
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

  Future<void> add(Employee employee) async {
    final created = await _addEmployee(employee);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  Future<void> update(Employee employee) async {
    final updated = await _updateEmployee(employee);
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

  List<Employee> _applyFilters(
    List<Employee> source,
    String query,
    String? status,
  ) {
    final q = query.trim().toLowerCase();
    return source.where((item) {
      final matchesStatus = status == null || item.status == status;
      final matchesQuery = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.department.toLowerCase().contains(q) ||
          item.position.toLowerCase().contains(q) ||
          item.email.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList(growable: false);
  }
}
