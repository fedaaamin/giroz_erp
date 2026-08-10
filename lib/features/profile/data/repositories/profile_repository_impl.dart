import 'package:giroz_erp/features/profile/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/profile/domain/entities/user_profile.dart';
import 'package:giroz_erp/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._local);

  final ProfileLocalDataSource _local;

  @override
  Future<UserProfile> getProfile() => _local.getProfile();

  @override
  Future<UserProfile> updateTwoFactor(bool enabled) =>
      _local.updateTwoFactor(enabled);

  @override
  Future<void> logout() => _local.logout();
}
