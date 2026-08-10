import 'package:giroz_erp/features/profile/domain/entities/user_profile.dart';

abstract class ProfileRepository {
  Future<UserProfile> getProfile();
  Future<UserProfile> updateTwoFactor(bool enabled);
  Future<void> logout();
}
