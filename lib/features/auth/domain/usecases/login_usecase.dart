import 'package:giroz_erp/features/auth/domain/entities/auth_params.dart';
import 'package:giroz_erp/features/auth/domain/entities/user_entity.dart';
import 'package:giroz_erp/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<UserEntity> call(AuthParams params) => _repository.login(params);
}

class RestoreSessionUseCase {
  const RestoreSessionUseCase(this._repository);

  final AuthRepository _repository;

  Future<UserEntity?> call() => _repository.restoreSession();
}

class LogoutUseCase {
  const LogoutUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.logout();
}
