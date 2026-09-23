import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/profile/data/repos/profile_repository.dart';
import 'package:giroz_erp/features/profile/logic/cubit/profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({required ProfileRepository repository})
      : _repository = repository,
        super(const ProfileState());

  final ProfileRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: ProfileStatus.loading, clearError: true));
    try {
      final profile = await _repository.getProfile();
      emit(state.copyWith(status: ProfileStatus.success, profile: profile));
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: 'Failed to load profile',
        ),
      );
    }
  }

  Future<void> setTwoFactor(bool enabled) async {
    try {
      final profile = await _repository.updateTwoFactor(enabled);
      emit(state.copyWith(status: ProfileStatus.success, profile: profile));
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: 'Failed to update 2FA',
        ),
      );
    }
  }

  Future<void> logout() async {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      await _repository.logout();
      emit(state.copyWith(status: ProfileStatus.loggedOut));
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: 'Logout failed',
        ),
      );
    }
  }
}
