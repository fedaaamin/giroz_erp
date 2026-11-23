import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/dashboard_summary_model.dart';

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
    Optional<String>? errorMessage,
  }) {
    return ProfileDashboardState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
    );
  }
}
