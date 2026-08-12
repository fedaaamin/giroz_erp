import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/domain/usecases/hr_usecases.dart';
import 'package:giroz_erp/features/hr/presentation/cubit/employees_state.dart';

class EmployeesCubit extends Cubit<EmployeesState> {
  EmployeesCubit({
    required GetEmployees getEmployees,
    required AddEmployee addEmployee,
    required UpdateEmployee updateEmployee,
  })  : _getEmployees = getEmployees,
        _addEmployee = addEmployee,
        _updateEmployee = updateEmployee,
        super(const EmployeesState());

  final GetEmployees _getEmployees;
  final AddEmployee _addEmployee;
  final UpdateEmployee _updateEmployee;

  static const departments = [
    'Engineering',
    'Sales',
    'HR',
    'Operations',
  ];

  static const positions = ['Manager', 'Lead', 'Architect', 'Specialist'];
  static const contractTypes = ['Full-time', 'Contract', 'Part-time'];
  static const statuses = ['Active', 'On Leave', 'Inactive'];

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _getEmployees();
      emit(
        state.copyWith(
          status: ListStatus.success,
          items: items,
          visibleItems: _apply(items, state),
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

  void toggleDepartmentChip(String department) {
    final next = state.departmentChip == department ? null : department;
    final nextState = state.copyWith(
      departmentChip: next,
      clearDepartmentChip: next == null,
    );
    emit(
      nextState.copyWith(visibleItems: _apply(state.items, nextState)),
    );
  }

  void applyFilters({
    required String query,
    String? department,
    String? position,
    String? contractType,
    required bool showTerminated,
  }) {
    final next = state.copyWith(
      query: query,
      filterDepartment: department,
      clearFilterDepartment: department == null,
      filterPosition: position,
      clearFilterPosition: position == null,
      contractType: contractType,
      clearContractType: contractType == null,
      showTerminated: showTerminated,
    );
    emit(next.copyWith(visibleItems: _apply(state.items, next)));
  }

  void resetFilters() {
    final next = state.copyWith(
      query: '',
      clearFilterDepartment: true,
      clearFilterPosition: true,
      clearContractType: true,
      showTerminated: false,
      clearDepartmentChip: true,
    );
    emit(next.copyWith(visibleItems: _apply(state.items, next)));
  }

  Future<void> add(Employee employee) async {
    final created = await _addEmployee(employee);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _apply(items, state),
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
        visibleItems: _apply(items, state),
      ),
    );
  }

  List<Employee> _apply(List<Employee> source, EmployeesState filters) {
    final q = filters.query.trim().toLowerCase();
    final dept = filters.departmentChip ?? filters.filterDepartment;

    return source.where((item) {
      if (!filters.showTerminated && item.terminated) return false;
      if (dept != null && item.department != dept) return false;
      if (filters.filterPosition != null &&
          !item.position.toLowerCase().contains(
                filters.filterPosition!.toLowerCase(),
              )) {
        return false;
      }
      if (filters.contractType != null &&
          item.contractType != filters.contractType) {
        return false;
      }
      if (q.isEmpty) return true;
      return item.name.toLowerCase().contains(q) ||
          item.department.toLowerCase().contains(q) ||
          item.position.toLowerCase().contains(q) ||
          item.email.toLowerCase().contains(q) ||
          item.id.toLowerCase().contains(q);
    }).toList(growable: false);
  }
}
