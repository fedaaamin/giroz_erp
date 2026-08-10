import 'package:giroz_erp/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:giroz_erp/features/auth/domain/entities/auth_params.dart';
import 'package:giroz_erp/features/auth/domain/entities/user_entity.dart';
import 'package:giroz_erp/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._local);

  final AuthLocalDataSource _local;

  @override
  Future<UserEntity> login(AuthParams params) async {
    final model = await _local.login(params);
    return model.toEntity();
  }

  @override
  Future<UserEntity?> restoreSession() async {
    final model = await _local.restoreSession();
    return model?.toEntity();
  }

  @override
  Future<void> logout() => _local.clearSession();
}
