import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_dashboard_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/profile/profile_dashboard_state.dart';

class ProfileDashboardCubit extends Cubit<ProfileDashboardState> {
  ProfileDashboardCubit({required HrDashboardRepository repository})
      : _repository = repository,
        super(const ProfileDashboardState());

  final HrDashboardRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: ProfileDashboardStatus.loading,
        errorMessage: const Optional(null),
      ),
    );
    try {
      final summary = await _repository.getProfileDashboard();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileDashboardStatus.ready,
          summary: summary,
          errorMessage: const Optional(null),
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileDashboardStatus.failure,
          errorMessage: Optional(error.message),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileDashboardStatus.failure,
          errorMessage: const Optional('Failed to load dashboard'),
        ),
      );
    }
  }
}
