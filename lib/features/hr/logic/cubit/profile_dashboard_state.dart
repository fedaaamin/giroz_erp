import 'package:giroz_erp/features/hr/data/models/dashboard_summary_model.dart';

enum ProfileDashboardStatus { initial, loading, ready, failure }

class ProfileDashboardState {
  const ProfileDashboardState({
    this.status = ProfileDashboardStatus.initial,
    this.summary = const DashboardSummaryModel(),
    this.errorMessage,
  });

  final ProfileDashboardStatus status;
  final DashboardSummaryModel summary;
  final String? errorMessage;

  ProfileDashboardState copyWith({
    ProfileDashboardStatus? status,
    DashboardSummaryModel? summary,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProfileDashboardState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
