import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_employees_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employees_state.dart';

class EmployeesCubit extends Cubit<EmployeesState> {
  EmployeesCubit({required HrEmployeesRepository repository})
    : _repository = repository,
      super(const EmployeesState());

  final HrEmployeesRepository _repository;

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
    emit(
      state.copyWith(
        status: ListStatus.loading,
        errorMessage: const Optional(null),
      ),
    );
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
          errorMessage: const Optional(null),
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: Optional(e.message),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: const Optional('Failed to load employees'),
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
    emit(state.copyWith(departmentId: Optional(next)));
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
        departmentId: Optional(departmentId),
        positionId: Optional(positionId),
      ),
    );
    await load();
  }

  Future<void> resetFilters() async {
    emit(
      state.copyWith(
        query: '',
        departmentId: const Optional(null),
        positionId: const Optional(null),
      ),
    );
    await load();
  }
}
