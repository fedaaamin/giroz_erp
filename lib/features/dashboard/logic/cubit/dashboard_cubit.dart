import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/dashboard/data/repos/dashboard_repository.dart';
import 'package:giroz_erp/features/dashboard/logic/cubit/dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({required DashboardRepository repository})
      : _repository = repository,
        super(const DashboardState());

  final DashboardRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: DashboardStatus.loading, clearError: true));
    try {
      final metrics = await _repository.getMetrics();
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
