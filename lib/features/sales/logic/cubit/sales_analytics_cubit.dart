import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_dashboard_filters.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/logic/cubit/sales_analytics_state.dart';

class SalesAnalyticsCubit extends Cubit<SalesAnalyticsState> {
  SalesAnalyticsCubit({required SalesRepository repository})
    : _repository = repository,
      super(const SalesAnalyticsState());

  final SalesRepository _repository;

  Future<void> load() => _load(state.filters);

  Future<void> applyFilters(SalesDashboardFilters filters) => _load(filters);

  Future<void> resetFilters() => _load(SalesDashboardFilters.empty);

  Future<void> _load(SalesDashboardFilters filters) async {
    emit(
      state.copyWith(
        status: SalesAnalyticsStatus.loading,
        filters: filters,
        clearError: true,
      ),
    );
    try {
      final dashboard = await _repository.getDashboard(filters: filters);
      emit(
        state.copyWith(
          status: SalesAnalyticsStatus.success,
          dashboard: dashboard,
          filters: filters,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: SalesAnalyticsStatus.failure,
          errorMessage: '$error',
          filters: filters,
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
}
