import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/dashboard/domain/usecases/get_dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/presentation/cubits/dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({required GetDashboardMetrics getDashboardMetrics})
      : _getDashboardMetrics = getDashboardMetrics,
        super(const DashboardState());

  final GetDashboardMetrics _getDashboardMetrics;

  Future<void> load() async {
    emit(state.copyWith(status: DashboardStatus.loading, clearError: true));
    try {
      final metrics = await _getDashboardMetrics();
      emit(
        state.copyWith(
          status: DashboardStatus.success,
          metrics: metrics,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: DashboardStatus.failure,
          errorMessage: 'Failed to load dashboard',
        ),
      );
    }
  }
}
