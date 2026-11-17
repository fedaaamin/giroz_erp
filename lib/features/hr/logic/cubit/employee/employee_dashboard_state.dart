import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance_models.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/dashboard_summary_model.dart';

enum EmployeeDashboardStatus { initial, loading, ready, actionLoading, failure }

class EmployeeDashboardState extends Equatable {
  const EmployeeDashboardState({
    this.status = EmployeeDashboardStatus.initial,
    this.summary = const DashboardSummaryModel(),
    this.today,
    this.attendanceSummary = const AttendanceSummaryModel(),
    this.withinOfficeZone,
    this.locationLabel,
    this.errorMessage,
    this.actionMessage,
  });

  final EmployeeDashboardStatus status;
  final DashboardSummaryModel summary;
  final AttendanceTodayModel? today;
  final AttendanceSummaryModel attendanceSummary;
  final bool? withinOfficeZone;
  final String? locationLabel;
  final String? errorMessage;
  final String? actionMessage;

  bool get isCheckedIn {
    final t = today;
    if (t != null) return t.isCheckedIn;
    return summary.isCheckedIn;
  }

  EmployeeDashboardState copyWith({
    EmployeeDashboardStatus? status,
    DashboardSummaryModel? summary,
    Optional<AttendanceTodayModel>? today,
    AttendanceSummaryModel? attendanceSummary,
    bool? withinOfficeZone,
    String? locationLabel,
    Optional<String>? errorMessage,
    Optional<String>? actionMessage,
  }) {
    return EmployeeDashboardState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      today: today != null ? today.value : this.today,
      attendanceSummary: attendanceSummary ?? this.attendanceSummary,
      withinOfficeZone: withinOfficeZone ?? this.withinOfficeZone,
      locationLabel: locationLabel ?? this.locationLabel,
      errorMessage:
          errorMessage != null ? errorMessage.value : this.errorMessage,
      actionMessage:
          actionMessage != null ? actionMessage.value : this.actionMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        summary,
        today,
        attendanceSummary,
        withinOfficeZone,
        locationLabel,
        errorMessage,
        actionMessage,
      ];
}
