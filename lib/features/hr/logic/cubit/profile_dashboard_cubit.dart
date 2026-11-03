import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/profile_dashboard_state.dart';

class ProfileDashboardCubit extends Cubit<ProfileDashboardState> {
  ProfileDashboardCubit({required HrRepository repository})
      : _repository = repository,
        super(const ProfileDashboardState());

  final HrRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: ProfileDashboardStatus.loading,
        clearError: true,
      ),
    );
    try {
      final summary = await _repository.getProfileDashboard();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileDashboardStatus.ready,
          summary: summary,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileDashboardStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileDashboardStatus.failure,
          errorMessage: 'Failed to load dashboard',
        ),
      );
    }
  }
}
