import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/profile/data/models/profile_password_change.dart';
import 'package:giroz_erp/features/profile/data/models/profile_personal_update.dart';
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
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: 'Failed to load profile',
        ),
      );
    }
  }

  Future<void> updatePersonal({
    required String name,
    required String address,
    required String phoneNumber,
  }) async {
    final current = state.profile;
    if (current == null) return;
    await _repository.updatePersonal(
      ProfilePersonalUpdate(
        name: name,
        address: address,
        phoneNumber: phoneNumber,
      ),
    );
    emit(
      state.copyWith(
        status: ProfileStatus.success,
        profile: current.withPersonal(
          name: name,
          address: address,
          phoneNumber: phoneNumber,
        ),
        clearError: true,
      ),
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    return _repository.changePassword(
      ProfilePasswordChange(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      ),
    );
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
