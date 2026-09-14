import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/hr/data/models/attendance_models.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard_summary_model.dart';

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
    AttendanceTodayModel? today,
    AttendanceSummaryModel? attendanceSummary,
    bool? withinOfficeZone,
    String? locationLabel,
    String? errorMessage,
    String? actionMessage,
    bool clearToday = false,
    bool clearError = false,
    bool clearActionMessage = false,
  }) {
    return EmployeeDashboardState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      today: clearToday ? null : (today ?? this.today),
      attendanceSummary: attendanceSummary ?? this.attendanceSummary,
      withinOfficeZone: withinOfficeZone ?? this.withinOfficeZone,
      locationLabel: locationLabel ?? this.locationLabel,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionMessage:
          clearActionMessage ? null : (actionMessage ?? this.actionMessage),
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
