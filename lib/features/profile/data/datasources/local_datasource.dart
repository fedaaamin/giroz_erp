import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/features/auth/domain/entities/user_entity.dart';
import 'package:giroz_erp/features/auth/domain/entities/user_role.dart';
import 'package:giroz_erp/features/profile/domain/entities/user_profile.dart';

class ProfileLocalDataSource {
  UserProfile _profile = const UserProfile(
    id: 'u1',
    displayName: 'Alexander Vance',
    fullName: 'Alexander Sterling Vance',
    email: 'alexander.vance@gmail.com',
    phone: '+201852345678',
    address: '12 Nile Corniche, Cairo, Egypt',
    role: 'Administrator',
    twoFactorEnabled: true,
  );

  void syncFromAuth(UserEntity user) {
    _profile = UserProfile(
      id: user.id,
      displayName: user.displayName,
      fullName: user.displayName,
      email: user.primaryEmail,
      phone: _profile.phone,
      address: _profile.address,
      role: user.role.label,
      twoFactorEnabled: user.role == UserRole.manager,
    );
  }

  Future<UserProfile> getProfile() async {
    await Future<void>.delayed(AppConstants.mockLatency);
    return _profile;
  }

  Future<UserProfile> updateTwoFactor(bool enabled) async {
    await Future<void>.delayed(AppConstants.mockLatency);
    _profile = _profile.copyWith(twoFactorEnabled: enabled);
    return _profile;
  }

  Future<void> logout() async {
    await Future<void>.delayed(AppConstants.mockLatency);
  }
}
