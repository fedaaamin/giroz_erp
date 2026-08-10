import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_dashboard.dart';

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
  });

  final SalesAnalyticsStatus status;
  final SalesDashboard? dashboard;
  final String? errorMessage;
  final int bottomNavIndex;
  final SalesRankingMode rankingMode;
  final bool rankingsExpanded;

  bool get isLoading => status == SalesAnalyticsStatus.loading;

  List<SalesRankingEntry> get activeRankings {
    final dash = dashboard;
    if (dash == null) return const [];
    return rankingMode == SalesRankingMode.customers
        ? dash.customerRankings
        : dash.teamRankings;
  }

  SalesAnalyticsState copyWith({
    SalesAnalyticsStatus? status,
    SalesDashboard? dashboard,
    String? errorMessage,
    int? bottomNavIndex,
    SalesRankingMode? rankingMode,
    bool? rankingsExpanded,
    bool clearError = false,
  }) {
    return SalesAnalyticsState(
      status: status ?? this.status,
      dashboard: dashboard ?? this.dashboard,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      bottomNavIndex: bottomNavIndex ?? this.bottomNavIndex,
      rankingMode: rankingMode ?? this.rankingMode,
      rankingsExpanded: rankingsExpanded ?? this.rankingsExpanded,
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
      ];
}
