import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/hr_dashboard_filters_state.dart';

class HrDashboardFiltersCubit extends Cubit<HrDashboardFiltersState> {
  HrDashboardFiltersCubit({required HrRepository repository})
      : _repository = repository,
        super(const HrDashboardFiltersState());

  final HrRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: HrDashboardFiltersStatus.loading,
        clearError: true,
      ),
    );
    try {
      final lookups = await _repository.getDashboardFilterLookups();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardFiltersStatus.ready,
          lookups: lookups,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardFiltersStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardFiltersStatus.failure,
          errorMessage: 'Failed to load dashboard filters',
        ),
      );
    }
  }
}
