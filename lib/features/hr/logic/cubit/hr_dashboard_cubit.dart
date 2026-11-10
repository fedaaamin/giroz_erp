import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/hr_dashboard_state.dart';

class HrDashboardCubit extends Cubit<HrDashboardState> {
  HrDashboardCubit({required HrRepository repository})
      : _repository = repository,
        super(const HrDashboardState());

  final HrRepository _repository;

  Future<void> load({
    String? dateRangeType,
    DateTime? from,
    DateTime? to,
    int? payrollId,
    int? departmentId,
    String? employeeId,
  }) async {
    emit(
      state.copyWith(
        status: HrDashboardStatus.loading,
        updating: HrDashboardUpdating.none,
        clearError: true,
      ),
    );
    try {
      final overview = await _repository.getDashboard(
        dateRangeType: dateRangeType,
        from: from,
        to: to,
        payrollId: payrollId,
        departmentId: departmentId,
        employeeId: employeeId,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardStatus.ready,
          overview: overview,
          updating: HrDashboardUpdating.none,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardStatus.failure,
          updating: HrDashboardUpdating.none,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardStatus.failure,
          updating: HrDashboardUpdating.none,
          errorMessage: 'Failed to load HR dashboard',
        ),
      );
    }
  }

  Future<void> loadDepartmentPayrolls({
    String? dateRangeType,
    DateTime? from,
    DateTime? to,
  }) async {
    emit(
      state.copyWith(
        updating: HrDashboardUpdating.payroll,
        clearError: true,
      ),
    );
    try {
      final next = await _repository.getDashboard(
        dateRangeType: dateRangeType,
        from: from,
        to: to,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardStatus.ready,
          overview: state.overview.copyWith(
            departmentPayrolls: next.departmentPayrolls,
          ),
          updating: HrDashboardUpdating.none,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      _emitSectionFailure(error.message);
    } catch (_) {
      if (isClosed) return;
      _emitSectionFailure('Failed to load department payrolls');
    }
  }

  Future<void> loadAttendance({
    int? payrollId,
    int? departmentId,
  }) async {
    emit(
      state.copyWith(
        updating: HrDashboardUpdating.attendance,
        clearError: true,
      ),
    );
    try {
      final attendance = await _repository.getAttendanceTracking(
        payrollId: payrollId,
        departmentId: departmentId,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardStatus.ready,
          overview: state.overview.copyWith(attendanceTracking: attendance),
          updating: HrDashboardUpdating.none,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      _emitSectionFailure(error.message);
    } catch (_) {
      if (isClosed) return;
      _emitSectionFailure('Failed to load attendance tracking');
    }
  }

  Future<void> loadPayslips({
    String? employeeId,
    String? dateRangeType,
    DateTime? from,
    DateTime? to,
  }) async {
    emit(
      state.copyWith(
        updating: HrDashboardUpdating.payslip,
        clearError: true,
      ),
    );
    try {
      final next = await _repository.getDashboard(
        employeeId: employeeId,
        dateRangeType: dateRangeType,
        from: from,
        to: to,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardStatus.ready,
          overview: state.overview.copyWith(
            payslipsAnalysis: next.payslipsAnalysis,
          ),
          updating: HrDashboardUpdating.none,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      _emitSectionFailure(error.message);
    } catch (_) {
      if (isClosed) return;
      _emitSectionFailure('Failed to load payslip analysis');
    }
  }

  void _emitSectionFailure(String? message) {
    emit(
      state.copyWith(
        updating: HrDashboardUpdating.none,
        errorMessage: message,
      ),
    );
  }
}
