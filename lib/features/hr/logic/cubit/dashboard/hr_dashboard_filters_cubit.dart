import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_dashboard_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/dashboard/hr_dashboard_filters_state.dart';

class HrDashboardFiltersCubit extends Cubit<HrDashboardFiltersState> {
  HrDashboardFiltersCubit({required HrDashboardRepository repository})
      : _repository = repository,
        super(const HrDashboardFiltersState());

  final HrDashboardRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: HrDashboardFiltersStatus.loading,
        errorMessage: const Optional(null),
      ),
    );
    try {
      final lookups = await _repository.getDashboardFilterLookups();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardFiltersStatus.ready,
          lookups: lookups,
          errorMessage: const Optional(null),
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardFiltersStatus.failure,
          errorMessage: Optional(error.message),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HrDashboardFiltersStatus.failure,
          errorMessage: const Optional('Failed to load dashboard filters'),
        ),
      );
    }
  }
}
