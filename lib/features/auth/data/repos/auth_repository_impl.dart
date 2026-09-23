import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/storage/token_storage.dart';
import 'package:giroz_erp/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:giroz_erp/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:giroz_erp/features/auth/data/models/login_response_model.dart';
import 'package:giroz_erp/features/auth/data/models/auth_params.dart';
import 'package:giroz_erp/features/auth/data/models/user.dart';
import 'package:giroz_erp/features/auth/data/models/auth_failure.dart';
import 'package:giroz_erp/features/auth/data/repos/auth_repository.dart';
import 'package:giroz_erp/features/auth/domain/entities/auth_session.dart';
import 'package:giroz_erp/features/auth/domain/entities/company_option.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
    required TokenStorage tokenStorage,
  }) : _remote = remote,
       _local = local,
       _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final TokenStorage _tokenStorage;

  @override
  Future<AuthSession> login(AuthParams params) async {
    final identifier = params.identifier.trim();
    final password = params.password.trim();
    if (identifier.isEmpty || password.isEmpty) {
      throw const AuthFailureException(AuthFailureCode.emptyFields);
    }

    try {
      final login = await _remote.login(params);
      return await _persistRemoteLogin(login, params);
    } on AuthFailureException catch (e) {
      if (!ApiConfig.useMockAuthFallback) rethrow;

      final canFallback =
          e.code == AuthFailureCode.network ||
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

  Future<AuthSession> _persistRemoteLogin(
    LoginResponseModel login,
    AuthParams params,
  ) async {
    final companyId = _defaultCompanyId(login, params.companyId);

    await _tokenStorage.save(
      accessToken: login.token,
      refreshToken: login.refreshToken,
      expiresAt: login.expiresAt,
      companyId: companyId,
      persist: params.rememberMe,
    );

    final user = User(
      id: login.employeeId.isEmpty
          ? 'emp_${login.email.hashCode.abs()}'
          : login.employeeId,
      identifier: login.email.isEmpty ? params.identifier.trim() : login.email,
      companyId: companyId,
      displayName: login.name.isEmpty
          ? params.identifier.trim().split('@').first
          : login.name,
      role: login.primaryRole,
      email: login.email.isEmpty ? params.identifier.trim() : login.email,
    );

    if (params.rememberMe) {
      await _local.saveSession(user);
      await _local.saveCompanies(login.companies);
    } else {
      await _local.clearSession();
    }

    return AuthSession(
      user: user,
      companyId: companyId,
      companies: login.companies,
    );
  }

  String _defaultCompanyId(LoginResponseModel login, String formCompanyId) {
    if (login.primaryCompanyId.trim().isNotEmpty) {
      return login.primaryCompanyId.trim();
    }
    for (final CompanyOption company in login.companies) {
      if (company.selected && company.value.trim().isNotEmpty) {
        return company.value.trim();
      }
    }
    final typed = formCompanyId.trim();
    if (typed.isNotEmpty) return typed;
    return ApiConfig.defaultCompanyId;
  }

  Future<AuthSession> _loginMock(AuthParams params) async {
    final user = await _local.login(params);
    await _tokenStorage.save(
      accessToken: 'mock-token-${user.id}',
      refreshToken: 'mock-refresh-${user.id}',
      companyId: user.companyId,
      persist: params.rememberMe,
    );
    if (params.rememberMe) {
      await _local.saveCompanies(const []);
    }
    return AuthSession(
      user: user,
      companyId: user.companyId,
      companies: const [],
    );
  }

  @override
  Future<AuthSession?> restoreSession() async {
    await _tokenStorage.load();
    final user = await _local.restoreSession();
    if (user == null) {
      await _tokenStorage.clear();
      return null;
    }
    if (!_tokenStorage.hasToken || _tokenStorage.isExpired) {
      await _tokenStorage.clear();
      await _local.clearSession();
      return null;
    }
    final savedCompany = (_tokenStorage.companyId ?? user.companyId).trim();
    return AuthSession(
      user: user,
      companyId: savedCompany.isEmpty ? user.companyId : savedCompany,
      companies: _local.readCompanies(),
    );
  }

  @override
  Future<void> selectCompany(
    String companyId,
    List<CompanyOption> companies,
  ) async {
    final remember = _local.rememberMe;
    await _tokenStorage.setCompanyId(companyId, persist: remember);
    if (!remember) return;
    await _local.updateSessionCompanyId(companyId);
    await _local.saveCompanies(companies);
  }

  @override
  Future<void> logout() async {
    if (_tokenStorage.hasToken) {
      await _remote.logout();
    }
    await _tokenStorage.clear();
    await _local.clearSession();
  }
}
