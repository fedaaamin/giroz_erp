import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_overview.dart';

enum HrDashboardStatus { initial, loading, ready, failure }

enum HrDashboardUpdating { none, payroll, attendance, payslip }

class HrDashboardState {
  const HrDashboardState({
    this.status = HrDashboardStatus.initial,
    this.overview = const HrDashboardOverview(),
    this.updating = HrDashboardUpdating.none,
    this.errorMessage,
    this.showPieDistribution = false,
    this.selectedEmployeeName = '',
    this.payrollDateRangeTypeId,
    this.payrollFrom,
    this.payrollTo,
    this.payslipDateRangeTypeId,
    this.payslipFrom,
    this.payslipTo,
    this.employeeId,
    this.attendancePayrollId,
    this.attendanceDepartmentId,
  });

  final HrDashboardStatus status;
  final HrDashboardOverview overview;
  final HrDashboardUpdating updating;
  final String? errorMessage;
  final bool showPieDistribution;
  final String selectedEmployeeName;
  final String? payrollDateRangeTypeId;
  final DateTime? payrollFrom;
  final DateTime? payrollTo;
  final String? payslipDateRangeTypeId;
  final DateTime? payslipFrom;
  final DateTime? payslipTo;
  final String? employeeId;
  final int? attendancePayrollId;
  final int? attendanceDepartmentId;

  bool get isLoading =>
      status == HrDashboardStatus.loading ||
      status == HrDashboardStatus.initial;

  bool get hasError => status == HrDashboardStatus.failure;

  bool get isUpdatingPayroll => updating == HrDashboardUpdating.payroll;
  bool get isUpdatingAttendance => updating == HrDashboardUpdating.attendance;
  bool get isUpdatingPayslip => updating == HrDashboardUpdating.payslip;

  String get displayEmployeeName {
    if (selectedEmployeeName.trim().isNotEmpty) {
      return selectedEmployeeName.trim();
    }
    return overview.payslipsAnalysis.employeeName.trim();
  }

  HrDashboardState copyWith({
    HrDashboardStatus? status,
    HrDashboardOverview? overview,
    HrDashboardUpdating? updating,
    Optional<String>? errorMessage,
    bool? showPieDistribution,
    String? selectedEmployeeName,
    Optional<String>? payrollDateRangeTypeId,
    Optional<DateTime>? payrollFrom,
    Optional<DateTime>? payrollTo,
    Optional<String>? payslipDateRangeTypeId,
    Optional<DateTime>? payslipFrom,
    Optional<DateTime>? payslipTo,
    Optional<String>? employeeId,
    Optional<int>? attendancePayrollId,
    Optional<int>? attendanceDepartmentId,
  }) {
    return HrDashboardState(
      status: status ?? this.status,
      overview: overview ?? this.overview,
      updating: updating ?? this.updating,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
      showPieDistribution: showPieDistribution ?? this.showPieDistribution,
      selectedEmployeeName: selectedEmployeeName ?? this.selectedEmployeeName,
      payrollDateRangeTypeId: payrollDateRangeTypeId != null
          ? payrollDateRangeTypeId.value
          : this.payrollDateRangeTypeId,
      payrollFrom:
          payrollFrom != null ? payrollFrom.value : this.payrollFrom,
      payrollTo: payrollTo != null ? payrollTo.value : this.payrollTo,
      payslipDateRangeTypeId: payslipDateRangeTypeId != null
          ? payslipDateRangeTypeId.value
          : this.payslipDateRangeTypeId,
      payslipFrom:
          payslipFrom != null ? payslipFrom.value : this.payslipFrom,
      payslipTo: payslipTo != null ? payslipTo.value : this.payslipTo,
      employeeId:
          employeeId != null ? employeeId.value : this.employeeId,
      attendancePayrollId: attendancePayrollId != null
          ? attendancePayrollId.value
          : this.attendancePayrollId,
      attendanceDepartmentId: attendanceDepartmentId != null
          ? attendanceDepartmentId.value
          : this.attendanceDepartmentId,
    );
  }
}
