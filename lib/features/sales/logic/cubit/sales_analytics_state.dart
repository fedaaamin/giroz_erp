import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_dashboard_filters.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_top_customer.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_ranking_entry.dart';

enum SalesAnalyticsStatus { initial, loading, success, failure }

enum SalesRankingMode { customers, teams }

class SalesAnalyticsState extends Equatable {
  const SalesAnalyticsState({
    this.status = SalesAnalyticsStatus.initial,
    this.dashboard,
    this.errorMessage,
    this.bottomNavIndex = 0,
    this.rankingMode = SalesRankingMode.customers,
    this.rankingsExpanded = false,
    this.filters = SalesDashboardFilters.empty,
  });

  final SalesAnalyticsStatus status;
  final SalesDashboard? dashboard;
  final String? errorMessage;
  final int bottomNavIndex;
  final SalesRankingMode rankingMode;
  final bool rankingsExpanded;
  final SalesDashboardFilters filters;

  bool get isLoading => status == SalesAnalyticsStatus.loading;

  List<SalesTopCustomer> get filteredTopCustomers {
    return dashboard?.topCustomers ?? const [];
  }

  List<SalesRankingEntry> get activeRankings {
    final dash = dashboard;
    if (dash == null) return const [];
    if (rankingMode == SalesRankingMode.teams) return dash.teamRankings;
    return dash.customerRankings;
  }

  SalesAnalyticsState copyWith({
    SalesAnalyticsStatus? status,
    SalesDashboard? dashboard,
    String? errorMessage,
    int? bottomNavIndex,
    SalesRankingMode? rankingMode,
    bool? rankingsExpanded,
    SalesDashboardFilters? filters,
    bool clearError = false,
  }) {
    return SalesAnalyticsState(
      status: status ?? this.status,
      dashboard: dashboard ?? this.dashboard,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      bottomNavIndex: bottomNavIndex ?? this.bottomNavIndex,
      rankingMode: rankingMode ?? this.rankingMode,
      rankingsExpanded: rankingsExpanded ?? this.rankingsExpanded,
      filters: filters ?? this.filters,
    );
  }

  @override
  List<Object?> get props => [
    status,
    dashboard,
    errorMessage,
    bottomNavIndex,
    rankingMode,
    rankingsExpanded,
    filters,
  ];
}
