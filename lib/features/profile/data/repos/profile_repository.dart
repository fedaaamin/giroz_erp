import 'package:giroz_erp/features/profile/data/models/user_profile.dart';

abstract class ProfileRepository {
  Future<UserProfile> getProfile();
  Future<UserProfile> updateTwoFactor(bool enabled);
  Future<void> logout();
}
