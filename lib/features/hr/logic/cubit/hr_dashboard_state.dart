import 'package:giroz_erp/features/hr/data/models/hr_dashboard_overview.dart';

enum HrDashboardStatus { initial, loading, ready, failure }

enum HrDashboardUpdating { none, payroll, attendance, payslip }

class HrDashboardState {
  const HrDashboardState({
    this.status = HrDashboardStatus.initial,
    this.overview = const HrDashboardOverview(),
    this.updating = HrDashboardUpdating.none,
    this.errorMessage,
  });

  final HrDashboardStatus status;
  final HrDashboardOverview overview;
  final HrDashboardUpdating updating;
  final String? errorMessage;

  bool get isLoading =>
      status == HrDashboardStatus.loading ||
      status == HrDashboardStatus.initial;

  bool get hasError => status == HrDashboardStatus.failure;

  bool get isUpdatingPayroll => updating == HrDashboardUpdating.payroll;
  bool get isUpdatingAttendance => updating == HrDashboardUpdating.attendance;
  bool get isUpdatingPayslip => updating == HrDashboardUpdating.payslip;

  HrDashboardState copyWith({
    HrDashboardStatus? status,
    HrDashboardOverview? overview,
    HrDashboardUpdating? updating,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HrDashboardState(
      status: status ?? this.status,
      overview: overview ?? this.overview,
      updating: updating ?? this.updating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
