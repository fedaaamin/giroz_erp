import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_attendance_repository.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_dashboard_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/dashboard/hr_dashboard_state.dart';

class HrDashboardCubit extends Cubit<HrDashboardState> {
  HrDashboardCubit({
    required HrDashboardRepository dashboard,
    required HrAttendanceRepository attendance,
  })  : _dashboard = dashboard,
        _attendance = attendance,
        super(const HrDashboardState());

  final HrDashboardRepository _dashboard;
  final HrAttendanceRepository _attendance;

  Future<void> reloadAll() => load();

  Future<void> load() async {
    emit(
      state.copyWith(
        status: HrDashboardStatus.loading,
        updating: HrDashboardUpdating.none,
        errorMessage: const Optional(null),
      ),
    );
    try {
      final overview = await _dashboard.getDashboard(
        dateRangeType: state.payrollDateRangeTypeId,
        from: state.payrollFrom,
        to: state.payrollTo,
        payrollId: state.attendancePayrollId,
        departmentId: state.attendanceDepartmentId,
        employeeId: state.employeeId,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardStatus.ready,
          overview: overview,
          updating: HrDashboardUpdating.none,
          errorMessage: const Optional(null),
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardStatus.failure,
          updating: HrDashboardUpdating.none,
          errorMessage: Optional(error.message),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardStatus.failure,
          updating: HrDashboardUpdating.none,
          errorMessage: const Optional('Failed to load HR dashboard'),
        ),
      );
    }
  }

  void toggleDistribution() {
    emit(
      state.copyWith(showPieDistribution: !state.showPieDistribution),
    );
  }

  Future<void> applyPayrollDateRange({
    String? dateRangeTypeId,
    DateTime? from,
    DateTime? to,
  }) async {
    emit(
      state.copyWith(
        payrollDateRangeTypeId: Optional(dateRangeTypeId),
        payrollFrom: Optional(from),
        payrollTo: Optional(to),
        updating: HrDashboardUpdating.payroll,
        errorMessage: const Optional(null),
      ),
    );
    await _reloadPayrollSection();
  }

  Future<void> applyAttendanceFilter({
    int? payrollId,
    int? departmentId,
  }) async {
    emit(
      state.copyWith(
        attendancePayrollId: Optional(payrollId),
        attendanceDepartmentId: Optional(departmentId),
        updating: HrDashboardUpdating.attendance,
        errorMessage: const Optional(null),
      ),
    );
    await _reloadAttendanceSection();
  }

  Future<void> applyPayslipFilter({
    String? dateRangeTypeId,
    DateTime? from,
    DateTime? to,
    String? employeeId,
    String? employeeName,
  }) async {
    emit(
      state.copyWith(
        payslipDateRangeTypeId: Optional(dateRangeTypeId),
        payslipFrom: Optional(from),
        payslipTo: Optional(to),
        employeeId: Optional(employeeId),
        selectedEmployeeName: employeeName?.trim().isNotEmpty == true
            ? employeeName!.trim()
            : state.selectedEmployeeName,
        updating: HrDashboardUpdating.payslip,
        errorMessage: const Optional(null),
      ),
    );
    await _reloadPayslipSection();
  }

  Future<void> _reloadPayrollSection() async {
    try {
      final next = await _dashboard.getDashboard(
        dateRangeType: state.payrollDateRangeTypeId,
        from: state.payrollFrom,
        to: state.payrollTo,
        payrollId: state.attendancePayrollId,
        departmentId: state.attendanceDepartmentId,
        employeeId: state.employeeId,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardStatus.ready,
          overview: state.overview.copyWith(
            departmentPayrolls: next.departmentPayrolls,
          ),
          updating: HrDashboardUpdating.none,
          errorMessage: const Optional(null),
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

  Future<void> _reloadAttendanceSection() async {
    try {
      final attendance = await _attendance.getAttendanceTracking(
        payrollId: state.attendancePayrollId,
        departmentId: state.attendanceDepartmentId,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardStatus.ready,
          overview: state.overview.copyWith(attendanceTracking: attendance),
          updating: HrDashboardUpdating.none,
          errorMessage: const Optional(null),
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

  Future<void> _reloadPayslipSection() async {
    try {
      final next = await _dashboard.getDashboard(
        dateRangeType: state.payslipDateRangeTypeId,
        from: state.payslipFrom,
        to: state.payslipTo,
        payrollId: state.attendancePayrollId,
        departmentId: state.attendanceDepartmentId,
        employeeId: state.employeeId,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardStatus.ready,
          overview: state.overview.copyWith(
            payslipsAnalysis: next.payslipsAnalysis,
          ),
          updating: HrDashboardUpdating.none,
          errorMessage: const Optional(null),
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
        errorMessage: Optional(message),
      ),
    );
  }
}
