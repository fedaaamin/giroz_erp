import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/features/profile/domain/entities/user_profile.dart';

class ProfileLocalDataSource {
  UserProfile _profile = const UserProfile(
    id: 'u1',
    displayName: 'Alexander Vance',
    fullName: 'Alexander Sterling Vance',
    email: 'alexander.vance@gmail.com',
    phone: '+201852345678',
    address: '722 Westview Terrace, Palo Alto, CA 94301',
    role: 'Administrator',
    twoFactorEnabled: true,
  );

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
