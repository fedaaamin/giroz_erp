import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';
import 'package:giroz_erp/core/storage/token_storage.dart';
import 'package:giroz_erp/features/auth/data/models/auth_failure.dart';
import 'package:giroz_erp/features/auth/data/models/auth_params.dart';
import 'package:giroz_erp/features/auth/data/models/login_response_model.dart';
import 'package:giroz_erp/features/auth/data/models/user.dart';
import 'package:giroz_erp/features/auth/data/models/user_role.dart';
import 'package:giroz_erp/features/auth/domain/entities/auth_session.dart';
import 'package:giroz_erp/features/auth/domain/entities/company_option.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepository {
  AuthRepository({
    required ApiClient client,
    required SharedPreferences prefs,
    required TokenStorage tokenStorage,
  }) : _client = client,
       _prefs = prefs,
       _tokenStorage = tokenStorage;

  final ApiClient _client;
  final SharedPreferences _prefs;
  final TokenStorage _tokenStorage;
  static const Duration _mockDelay = Duration(seconds: 1);

  static const mockAccounts = <_MockAccount>[
    _MockAccount(
      id: 'u-admin',
      email: 'admin@gmail.com',
      password: '123456',
      companyId: 'GIROZ',
      displayName: 'Admin',
      role: UserRole.manager,
    ),
    _MockAccount(
      id: 'u-manager',
      email: 'manager@giroz.com',
      password: '123456',
      companyId: 'GIROZ',
      displayName: 'Sara Mohamed',
      role: UserRole.manager,
    ),
    _MockAccount(
      id: 'u-employee',
      email: 'employee@giroz.com',
      password: '123456',
      companyId: 'GIROZ',
      displayName: 'Omar Ahmed',
      role: UserRole.employee,
    ),
    _MockAccount(
      id: 'u-yousef',
      email: 'yousef@test.com',
      password: '123456',
      companyId: 'GIROZ',
      displayName: 'Yousef',
      role: UserRole.employee,
    ),
  ];

  Future<AuthSession> login(AuthParams params) async {
    final identifier = params.identifier.trim();
    final password = params.password.trim();
    if (identifier.isEmpty || password.isEmpty) {
      throw const AuthFailureException(AuthFailureCode.emptyFields);
    }

    try {
      final login = await _loginRemote(params);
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

  Future<AuthSession?> restoreSession() async {
    await _tokenStorage.load();

    final savedBaseUrl = _tokenStorage.baseUrl;
    if (savedBaseUrl != null && savedBaseUrl.isNotEmpty) {
      _client.updateBaseUrl(savedBaseUrl);
    }

    final user = await _restoreLocalSession();
    if (user == null) {
      await _tokenStorage.clear();
      return null;
    }
    if (!_tokenStorage.hasToken || _tokenStorage.isExpired) {
      final refreshed = await _tryRefreshPersistedTokens();
      if (!refreshed) {
        await _tokenStorage.clear();
        await _clearSession();
        return null;
      }
    }
    final savedCompany = (_tokenStorage.companyId ?? user.companyId).trim();
    return AuthSession(
      user: user,
      companyId: savedCompany.isEmpty ? user.companyId : savedCompany,
      companies: _readCompanies(),
    );
  }

  /// Cold start: access expired → refresh once before wiping session.
  Future<bool> _tryRefreshPersistedTokens() async {
    final previousRefresh = _tokenStorage.refreshToken?.trim() ?? '';
    if (previousRefresh.isEmpty) return false;
    try {
      final login = await refresh(previousRefresh);
      if (login.token.isEmpty) return false;
      final nextRefresh = login.refreshToken.isEmpty
          ? previousRefresh
          : login.refreshToken;
      await _tokenStorage.save(
        accessToken: login.token,
        refreshToken: nextRefresh,
        expiresAt: login.expiresAt,
        baseUrl: login.baseUrl.isEmpty ? null : login.baseUrl,
        persist: true,
      );
      if (login.baseUrl.isNotEmpty) {
        _client.updateBaseUrl(login.baseUrl);
      }
      return true;
    } on AuthFailureException {
      return false;
    }
  }

  Future<void> selectCompany(
    String companyId,
    List<CompanyOption> companies,
  ) async {
    final remember = _rememberMe;
    await _tokenStorage.setCompanyId(companyId, persist: remember);
    if (!remember) return;
    await _updateSessionCompanyId(companyId);
    await _saveCompanies(companies);
  }

  Future<void> logout() async {
    if (_tokenStorage.hasToken) {
      await _logoutRemote();
    }
    await _tokenStorage.clear();
    await _clearSession();
  }

  Future<LoginResponseModel> refresh(String refreshToken) async {
    try {
      final response = await _client.post<Map<String, dynamic>>(
        ApiConfig.refresh,
        data: {'RefreshToken': refreshToken},
        options: Options(extra: const {'skipAuth': true}),
      );
      return _loginFromBody(response.data, requireToken: true);
    } on AuthFailureException {
      rethrow;
    } on ApiException catch (e) {
      throw AuthFailureException(AuthFailureCode.network, e.message);
    }
  }

  Future<AuthSession> _persistRemoteLogin(
    LoginResponseModel login,
    AuthParams params,
  ) async {
    final companyId = _defaultCompanyId(login);

    final baseUrl = login.baseUrl.trim();

    await _tokenStorage.save(
      accessToken: login.token,
      refreshToken: login.refreshToken,
      expiresAt: login.expiresAt,
      companyId: companyId,
      baseUrl: baseUrl.isEmpty ? null : baseUrl,
      persist: params.rememberMe,
    );

    if (baseUrl.isNotEmpty) {
      _client.updateBaseUrl(baseUrl);
    }

    final email = login.email.isEmpty ? params.identifier.trim() : login.email;
    final role =
        _isAdminManagerEmail(email) || _isAdminManagerEmail(params.identifier)
        ? UserRole.manager
        : UserRole.fromApiRolesAndClaims(login.roles, login.claims);

    final employeeId = login.employeeId.isEmpty
        ? 'emp_${login.email.hashCode.abs()}'
        : login.employeeId;
    final user = User(
      id: employeeId,
      userId: login.userId.trim().isEmpty ? employeeId : login.userId.trim(),
      identifier: email,
      companyId: companyId,
      displayName: login.name.isEmpty
          ? params.identifier.trim().split('@').first
          : login.name,
      role: role,
      email: email,
    );

    if (params.rememberMe) {
      await _saveSession(user);
      await _saveCompanies(login.companies);
    } else {
      await _clearSession();
    }

    return AuthSession(
      user: user,
      companyId: companyId,
      companies: login.companies,
    );
  }

  /// Interim: hard-map known admin login to manager HR hub.
  static bool _isAdminManagerEmail(String raw) {
    return raw.trim().toLowerCase() == 'admin@gmail.com';
  }

  /// Header `CompanyId` after login — never the login-form company name.
  /// 1) auth `PrimaryCompanyId`  2) selected company  3) first company  4) default.
  String _defaultCompanyId(LoginResponseModel login) {
    final primary = login.primaryCompanyId.trim();
    if (primary.isNotEmpty) return primary;

    for (final CompanyOption company in login.companies) {
      if (company.selected && company.value.trim().isNotEmpty) {
        return company.value.trim();
      }
    }
    for (final CompanyOption company in login.companies) {
      if (company.value.trim().isNotEmpty) return company.value.trim();
    }
    return ApiConfig.defaultCompanyId;
  }

  Future<AuthSession> _loginMock(AuthParams params) async {
    final user = await _loginLocal(params);
    await _tokenStorage.save(
      accessToken: 'mock-token-${user.id}',
      refreshToken: 'mock-refresh-${user.id}',
      companyId: user.companyId,
      persist: params.rememberMe,
    );
    if (params.rememberMe) {
      await _saveCompanies(const []);
    }
    return AuthSession(
      user: user,
      companyId: user.companyId,
      companies: const [],
    );
  }

  Future<LoginResponseModel> _loginRemote(AuthParams params) async {
    final username = params.identifier.trim();
    final password = params.password.trim();
    if (username.isEmpty || password.isEmpty) {
      throw const AuthFailureException(AuthFailureCode.emptyFields);
    }

    final companyName = params.companyId.trim();
    try {
      final response = await _client.post<Map<String, dynamic>>(
        ApiConfig.login,
        data: <String, dynamic>{
          'Username': username,
          'Password': password,
          if (companyName.isNotEmpty) 'CompanyName': companyName,
          if (params.deviceId != null && params.deviceId!.isNotEmpty)
            'DeviceId': params.deviceId,
          if (params.deviceToken != null && params.deviceToken!.isNotEmpty)
            'DeviceToken': params.deviceToken,
        },
        options: Options(
          // Login-form company name is body `CompanyName` only — not `CompanyId` header.
          extra: const {'skipAuth': true},
        ),
      );

      return _loginFromBody(
        response.data,
        useApiMessage: true,
        requireToken: true,
      );
    } on AuthFailureException {
      rethrow;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        throw AuthFailureException(
          AuthFailureCode.invalidCredentials,
          e.message,
        );
      }
      throw AuthFailureException(AuthFailureCode.network, e.message);
    }
  }

  Future<void> _logoutRemote({String? deviceId}) async {
    try {
      await _client.post<Map<String, dynamic>>(
        ApiConfig.logout,
        data: {
          if (deviceId != null && deviceId.isNotEmpty) 'DeviceId': deviceId,
        },
      );
    } on ApiException {
      // Local logout still proceeds even if remote fails.
    }
  }

  LoginResponseModel _loginFromBody(
    Map<String, dynamic>? body, {
    bool useApiMessage = false,
    bool requireToken = false,
  }) {
    if (body == null) {
      throw const AuthFailureException(AuthFailureCode.unknown);
    }
    final parsed = ApiResponse.fromJson(
      body,
      (raw) =>
          LoginResponseModel.fromJson(Map<String, dynamic>.from(raw as Map)),
    );
    if (!parsed.success || parsed.data == null) {
      throw AuthFailureException(
        AuthFailureCode.invalidCredentials,
        useApiMessage && parsed.message.isNotEmpty ? parsed.message : null,
      );
    }
    if (requireToken && parsed.data!.token.isEmpty) {
      throw const AuthFailureException(AuthFailureCode.unknown);
    }
    return parsed.data!;
  }

  Future<User> _loginLocal(AuthParams params) async {
    await Future<void>.delayed(_mockDelay);

    final identifier = params.identifier.trim();
    final password = params.password.trim();
    final companyId = params.companyId.trim();

    if (identifier.isEmpty || password.isEmpty) {
      throw const AuthFailureException(AuthFailureCode.emptyFields);
    }

    final account = _findAccount(
      identifier: identifier,
      password: password,
      companyId: companyId.isEmpty ? 'GIROZ' : companyId,
    );
    if (account == null) {
      throw const AuthFailureException(AuthFailureCode.invalidCredentials);
    }

    final user = User(
      id: account.id,
      userId: account.id,
      identifier: account.email,
      companyId: account.companyId,
      displayName: account.displayName,
      role: account.role,
      email: account.email,
    );

    if (params.rememberMe) {
      await _saveSession(user);
    } else {
      await _clearSession();
    }

    return user;
  }

  _MockAccount? _findAccount({
    required String identifier,
    required String password,
    required String companyId,
  }) {
    final emailKey = identifier.toLowerCase();
    final companyKey = companyId.toLowerCase();
    for (final account in mockAccounts) {
      final matchEmail =
          account.email.toLowerCase() == emailKey ||
          account.email.toLowerCase().split('@').first == emailKey ||
          account.role.name == emailKey;
      final matchCompany =
          companyKey.isEmpty ||
          companyKey == 'giroz' ||
          account.companyId.toLowerCase() == companyKey;
      final matchPassword = account.password == password;
      if (matchEmail && matchCompany && matchPassword) return account;
    }
    return null;
  }

  Future<User?> _restoreLocalSession() async {
    final remember = _prefs.getBool(AppConstants.prefsRememberMeKey) ?? false;
    if (!remember) return null;

    final id = _prefs.getString(AppConstants.prefsSessionUserIdKey);
    final authUserId = _prefs.getString(AppConstants.prefsSessionAuthUserIdKey);
    final identifier = _prefs.getString(AppConstants.prefsSessionIdentifierKey);
    final companyId = _prefs.getString(AppConstants.prefsSessionCompanyIdKey);
    final displayName = _prefs.getString(
      AppConstants.prefsSessionDisplayNameKey,
    );
    final role = UserRole.fromPersisted(
      _prefs.getString(AppConstants.prefsSessionRoleKey),
    );
    final email = _prefs.getString(AppConstants.prefsSessionEmailKey) ?? '';

    if (id == null ||
        identifier == null ||
        companyId == null ||
        displayName == null ||
        role == null) {
      return null;
    }

    return User(
      id: id,
      userId: (authUserId == null || authUserId.trim().isEmpty)
          ? id
          : authUserId.trim(),
      identifier: identifier,
      companyId: companyId,
      displayName: displayName,
      role: role,
      email: email.isEmpty ? identifier : email,
    );
  }

  Future<void> _clearSession() async {
    await _prefs.remove(AppConstants.prefsRememberMeKey);
    await _prefs.remove(AppConstants.prefsSessionUserIdKey);
    await _prefs.remove(AppConstants.prefsSessionAuthUserIdKey);
    await _prefs.remove(AppConstants.prefsSessionIdentifierKey);
    await _prefs.remove(AppConstants.prefsSessionCompanyIdKey);
    await _prefs.remove(AppConstants.prefsSessionDisplayNameKey);
    await _prefs.remove(AppConstants.prefsSessionRoleKey);
    await _prefs.remove(AppConstants.prefsSessionEmailKey);
    await _prefs.remove(AppConstants.prefsSessionCompaniesKey);
  }

  bool get _rememberMe =>
      _prefs.getBool(AppConstants.prefsRememberMeKey) ?? false;

  Future<void> _updateSessionCompanyId(String companyId) async {
    await _prefs.setString(AppConstants.prefsSessionCompanyIdKey, companyId);
  }

  Future<void> _saveCompanies(List<CompanyOption> companies) async {
    await _prefs.setString(
      AppConstants.prefsSessionCompaniesKey,
      jsonEncode(companies.map((company) => company.toJson()).toList()),
    );
  }

  List<CompanyOption> _readCompanies() {
    final raw = _prefs.getString(AppConstants.prefsSessionCompaniesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map)
            CompanyOption.fromJson(Map<String, dynamic>.from(item)),
      ];
    } on FormatException {
      return const [];
    }
  }

  Future<void> _saveSession(User user) async {
    await _prefs.setBool(AppConstants.prefsRememberMeKey, true);
    await _prefs.setString(AppConstants.prefsSessionUserIdKey, user.id);
    await _prefs.setString(
      AppConstants.prefsSessionAuthUserIdKey,
      user.salesPersonId,
    );
    await _prefs.setString(
      AppConstants.prefsSessionIdentifierKey,
      user.identifier,
    );
    await _prefs.setString(
      AppConstants.prefsSessionCompanyIdKey,
      user.companyId,
    );
    await _prefs.setString(
      AppConstants.prefsSessionDisplayNameKey,
      user.displayName,
    );
    await _prefs.setString(AppConstants.prefsSessionRoleKey, user.role.name);
    await _prefs.setString(
      AppConstants.prefsSessionEmailKey,
      user.primaryEmail,
    );
  }
}

class _MockAccount {
  const _MockAccount({
    required this.email,
    required this.password,
    required this.companyId,
    required this.displayName,
    required this.role,
    required this.id,
  });

  final String email;
  final String password;
  final String companyId;
  final String displayName;
  final UserRole role;
  final String id;
}
