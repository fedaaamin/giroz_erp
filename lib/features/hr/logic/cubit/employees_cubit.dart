import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/models/employee.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employees_state.dart';

class EmployeesCubit extends Cubit<EmployeesState> {
  EmployeesCubit({required HrRepository repository})
      : _repository = repository,
        super(const EmployeesState());

  final HrRepository _repository;

  /// Fallback for add/filter forms when team list empty.
  static const departments = [
    'Engineering',
    'Sales',
    'HR',
    'Operations',
  ];

  static const positions = ['Manager', 'Lead', 'Architect', 'Specialist'];
  static const contractTypes = ['Full-time', 'Contract', 'Part-time'];
  static const statuses = ['Active', 'On Leave', 'Inactive'];

  /// Unique departments from loaded team list (chips).
  List<String> get departmentOptions {
    final set = <String>{};
    for (final e in state.items) {
      final d = e.department.trim();
      if (d.isNotEmpty) set.add(d);
    }
    final list = set.toList()..sort();
    return list.isEmpty ? departments : list;
  }

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _repository.getEmployees();
      emit(
        state.copyWith(
          status: ListStatus.success,
          items: items,
          visibleItems: _apply(items, state),
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: e.message,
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
    final created = await _repository.addEmployee(employee);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _apply(items, state),
      ),
    );
  }

  Future<void> update(Employee employee) async {
    final updated = await _repository.updateEmployee(employee);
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
