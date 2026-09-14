import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/storage/token_storage.dart';
import 'package:giroz_erp/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:giroz_erp/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:giroz_erp/features/auth/data/models/login_response_model.dart';
import 'package:giroz_erp/features/auth/data/models/user_model.dart';
import 'package:giroz_erp/features/auth/domain/entities/auth_params.dart';
import 'package:giroz_erp/features/auth/domain/entities/user_entity.dart';
import 'package:giroz_erp/features/auth/domain/failures/auth_failure.dart';
import 'package:giroz_erp/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
    required TokenStorage tokenStorage,
  })  : _remote = remote,
        _local = local,
        _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final TokenStorage _tokenStorage;

  @override
  Future<UserEntity> login(AuthParams params) async {
    final identifier = params.identifier.trim();
    final password = params.password.trim();
    if (identifier.isEmpty || password.isEmpty) {
      throw const AuthFailureException(AuthFailureCode.emptyFields);
    }

    try {
      final login = await _remote.login(params);
      return _persistRemoteLogin(login, params);
    } on AuthFailureException catch (e) {
      if (!ApiConfig.useMockAuthFallback) rethrow;

      // Demo manager/employee: API rejects → use local mock.
      // Real wrong password: mock also fails → keep original error.
      final canFallback = e.code == AuthFailureCode.network ||
          e.code == AuthFailureCode.invalidCredentials ||
          e.code == AuthFailureCode.unknown;
      if (!canFallback) rethrow;

      try {
        return await _loginMock(params);
      } on AuthFailureException {
        throw e;
      }
    }
  }

  Future<UserEntity> _persistRemoteLogin(
    LoginResponseModel login,
    AuthParams params,
  ) async {
    await _tokenStorage.save(
      accessToken: login.token,
      refreshToken: login.refreshToken,
      expiresAt: login.expiresAt,
      persist: params.rememberMe,
    );

    final user = UserModel(
      id: login.employeeId.isEmpty
          ? 'emp_${login.email.hashCode.abs()}'
          : login.employeeId,
      identifier: login.email.isEmpty ? params.identifier.trim() : login.email,
      companyId: params.companyId.trim().isEmpty ? 'GIROZ' : params.companyId.trim(),
      displayName: login.name.isEmpty
          ? params.identifier.trim().split('@').first
          : login.name,
      role: login.primaryRole,
      email: login.email.isEmpty ? params.identifier.trim() : login.email,
    );

    if (params.rememberMe) {
      await _local.saveSession(user);
    } else {
      await _local.clearSession();
    }

    return user;
  }

  Future<UserEntity> _loginMock(AuthParams params) async {
    final user = await _local.login(params);
    await _tokenStorage.save(
      accessToken: 'mock-token-${user.id}',
      refreshToken: 'mock-refresh-${user.id}',
      persist: params.rememberMe,
    );
    return user;
  }

  @override
  Future<UserEntity?> restoreSession() async {
    await _tokenStorage.load();
    final user = await _local.restoreSession();
    if (user == null) {
      await _tokenStorage.clear();
      return null;
    }
    if (!_tokenStorage.hasToken) {
      await _local.clearSession();
      return null;
    }
    return user;
  }

  @override
  Future<void> logout() async {
    // Token already cleared on 401 — skip useless remote call.
    if (_tokenStorage.hasToken) {
      await _remote.logout();
    }
    await _tokenStorage.clear();
    await _local.clearSession();
  }
}
