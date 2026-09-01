import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard_filters.dart';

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

  List<String> get salesPersonFilterOptions {
    final dash = dashboard;
    if (dash == null) return const [];
    return List<String>.unmodifiable(dash.salesPersons);
  }

  List<String> get customerFilterOptions {
    final dash = dashboard;
    if (dash == null) return const [];
    final names = <String>{
      ...dash.topCustomers.map((e) => e.name),
      ...dash.customerRankings.map((e) => e.name),
    };
    return names.toList(growable: false)..sort();
  }

  List<SalesTopCustomer> get filteredTopCustomers {
    final dash = dashboard;
    if (dash == null) return const [];
    if (filters.customers.isEmpty) return dash.topCustomers;
    final selected = filters.customers.toSet();
    return dash.topCustomers
        .where((c) => selected.contains(c.name))
        .toList(growable: false);
  }

  List<SalesRankingEntry> get activeRankings {
    final dash = dashboard;
    if (dash == null) return const [];
    if (rankingMode == SalesRankingMode.teams) {
      return dash.teamRankings;
    }
    final source = dash.customerRankings;
    if (filters.customers.isEmpty) return source;
    final selected = filters.customers.toSet();
    return source
        .where((e) => selected.contains(e.name))
        .toList(growable: false);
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
