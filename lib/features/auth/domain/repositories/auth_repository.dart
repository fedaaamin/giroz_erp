import 'package:giroz_erp/features/auth/domain/entities/auth_params.dart';
import 'package:giroz_erp/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login(AuthParams params);
  Future<UserEntity?> restoreSession();
  Future<void> logout();
}
