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

  /// Fallback for add form when lookups empty.
  static const departments = [
    'Engineering',
    'Sales',
    'HR',
    'Operations',
  ];

  static const positions = ['Manager', 'Lead', 'Architect', 'Specialist'];
  static const statuses = ['Active', 'On Leave', 'Inactive'];

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _repository.getEmployees(
        departmentId: state.departmentId,
        positionId: state.positionId,
        search: state.query,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ListStatus.success,
          items: items,
          visibleItems: items,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: 'Failed to load employees',
        ),
      );
    }
  }

  Future<void> loadFilterLookups({bool force = false}) async {
    if (isClosed) return;
    if (!force && (state.lookupsLoaded || state.lookupsLoading)) return;
    emit(state.copyWith(lookupsLoading: true));
    try {
      final lookups = await _repository.getEmployeeFilterLookups();
      if (isClosed) return;
      emit(
        state.copyWith(
          lookups: lookups,
          lookupsLoading: false,
          lookupsLoaded: true,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(lookupsLoading: false));
    }
  }

  Future<void> toggleDepartmentChip(int departmentId) async {
    final next = state.departmentId == departmentId ? null : departmentId;
    emit(
      state.copyWith(
        departmentId: next,
        clearDepartmentId: next == null,
      ),
    );
    await load();
  }

  Future<void> applyFilters({
    required String query,
    int? departmentId,
    int? positionId,
  }) async {
    emit(
      state.copyWith(
        query: query,
        departmentId: departmentId,
        clearDepartmentId: departmentId == null,
        positionId: positionId,
        clearPositionId: positionId == null,
      ),
    );
    await load();
  }

  Future<void> resetFilters() async {
    emit(
      state.copyWith(
        query: '',
        clearDepartmentId: true,
        clearPositionId: true,
      ),
    );
    await load();
  }

  Future<void> add(Employee employee) async {
    final created = await _repository.addEmployee(employee);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: items,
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
        visibleItems: items,
      ),
    );
  }
}
