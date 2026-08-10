import 'package:giroz_erp/features/profile/domain/entities/user_profile.dart';
import 'package:giroz_erp/features/profile/domain/repositories/profile_repository.dart';

class GetProfile {
  const GetProfile(this._repository);
  final ProfileRepository _repository;
  Future<UserProfile> call() => _repository.getProfile();
}

class UpdateTwoFactor {
  const UpdateTwoFactor(this._repository);
  final ProfileRepository _repository;
  Future<UserProfile> call(bool enabled) => _repository.updateTwoFactor(enabled);
}

class LogoutUser {
  const LogoutUser(this._repository);
  final ProfileRepository _repository;
  Future<void> call() => _repository.logout();
}
