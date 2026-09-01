import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/profile/domain/usecases/profile_usecases.dart';
import 'package:giroz_erp/features/profile/presentation/cubits/profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required GetProfile getProfile,
    required UpdateTwoFactor updateTwoFactor,
    required LogoutUser logoutUser,
  })  : _getProfile = getProfile,
        _updateTwoFactor = updateTwoFactor,
        _logoutUser = logoutUser,
        super(const ProfileState());

  final GetProfile _getProfile;
  final UpdateTwoFactor _updateTwoFactor;
  final LogoutUser _logoutUser;

  Future<void> load() async {
    emit(state.copyWith(status: ProfileStatus.loading, clearError: true));
    try {
      final profile = await _getProfile();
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
      final profile = await _updateTwoFactor(enabled);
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
      await _logoutUser();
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
