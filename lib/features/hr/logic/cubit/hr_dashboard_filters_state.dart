import 'package:giroz_erp/features/hr/data/models/hr_dashboard_filter_lookups.dart';

enum HrDashboardFiltersStatus { initial, loading, ready, failure }

class HrDashboardFiltersState {
  const HrDashboardFiltersState({
    this.status = HrDashboardFiltersStatus.initial,
    this.lookups = const HrDashboardFilterLookups(),
    this.errorMessage,
  });

  final HrDashboardFiltersStatus status;
  final HrDashboardFilterLookups lookups;
  final String? errorMessage;

  HrDashboardFiltersState copyWith({
    HrDashboardFiltersStatus? status,
    HrDashboardFilterLookups? lookups,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HrDashboardFiltersState(
      status: status ?? this.status,
      lookups: lookups ?? this.lookups,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
