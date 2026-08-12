import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard_filters.dart';
import 'package:giroz_erp/features/sales/domain/usecases/sales_usecases.dart';
import 'package:giroz_erp/features/sales/presentation/dashboard/cubit/sales_analytics_state.dart';

class SalesAnalyticsCubit extends Cubit<SalesAnalyticsState> {
  SalesAnalyticsCubit({required GetSalesDashboard getSalesDashboard})
      : _getSalesDashboard = getSalesDashboard,
        super(const SalesAnalyticsState());

  final GetSalesDashboard _getSalesDashboard;

  Future<void> load() async {
    emit(state.copyWith(
      status: SalesAnalyticsStatus.loading,
      clearError: true,
    ));
    try {
      final dashboard = await _getSalesDashboard();
      emit(
        state.copyWith(
          status: SalesAnalyticsStatus.success,
          dashboard: dashboard,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SalesAnalyticsStatus.failure,
          errorMessage: 'Failed to load sales dashboard',
        ),
      );
    }
  }

  void setBottomNavIndex(int index) {
    if (index == state.bottomNavIndex) return;
    emit(state.copyWith(bottomNavIndex: index));
  }

  void setRankingMode(SalesRankingMode mode) {
    if (mode == state.rankingMode) return;
    emit(state.copyWith(rankingMode: mode, rankingsExpanded: false));
  }

  void toggleRankingsExpanded() {
    emit(state.copyWith(rankingsExpanded: !state.rankingsExpanded));
  }

  void applyFilters(SalesDashboardFilters filters) {
    emit(state.copyWith(filters: filters));
  }

  void resetFilters() {
    if (state.filters.isEmpty) return;
    emit(state.copyWith(filters: SalesDashboardFilters.empty));
  }
}
