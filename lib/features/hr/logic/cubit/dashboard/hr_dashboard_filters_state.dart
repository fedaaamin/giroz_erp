import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';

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
    Optional<String>? errorMessage,
  }) {
    return HrDashboardFiltersState(
      status: status ?? this.status,
      lookups: lookups ?? this.lookups,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
    );
  }
}
