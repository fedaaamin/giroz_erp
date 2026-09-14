import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/features/auth/data/models/user_model.dart';
import 'package:giroz_erp/features/auth/domain/entities/auth_params.dart';
import 'package:giroz_erp/features/auth/domain/entities/user_role.dart';
import 'package:giroz_erp/features/auth/domain/failures/auth_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class AuthLocalDataSource {
  AuthLocalDataSource(this._prefs);

  final SharedPreferences _prefs;
  static const Duration _mockDelay = Duration(seconds: 1);

  /// Demo accounts — each email/password pair is unique.
  static const mockAccounts = <_MockAccount>[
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
  ];

  Future<UserModel> login(AuthParams params) async {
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

    final user = UserModel(
      id: account.id,
      identifier: account.email,
      companyId: account.companyId,
      displayName: account.displayName,
      role: account.role,
      email: account.email,
    );

    if (params.rememberMe) {
      await saveSession(user);
    } else {
      await clearSession();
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
      final matchEmail = account.email.toLowerCase() == emailKey ||
          account.email.toLowerCase().split('@').first == emailKey ||
          account.role.name == emailKey;
      final matchCompany = companyKey.isEmpty ||
          companyKey == 'giroz' ||
          account.companyId.toLowerCase() == companyKey;
      final matchPassword = account.password == password;
      if (matchEmail && matchCompany && matchPassword) return account;
    }
    return null;
  }

  Future<UserModel?> restoreSession() async {
    final remember = _prefs.getBool(AppConstants.prefsRememberMeKey) ?? false;
    if (!remember) return null;

    final id = _prefs.getString(AppConstants.prefsSessionUserIdKey);
    final identifier = _prefs.getString(AppConstants.prefsSessionIdentifierKey);
    final companyId = _prefs.getString(AppConstants.prefsSessionCompanyIdKey);
    final displayName =
        _prefs.getString(AppConstants.prefsSessionDisplayNameKey);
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

    return UserModel(
      id: id,
      identifier: identifier,
      companyId: companyId,
      displayName: displayName,
      role: role,
      email: email.isEmpty ? identifier : email,
    );
  }

  Future<void> clearSession() async {
    await _prefs.remove(AppConstants.prefsRememberMeKey);
    await _prefs.remove(AppConstants.prefsSessionUserIdKey);
    await _prefs.remove(AppConstants.prefsSessionIdentifierKey);
    await _prefs.remove(AppConstants.prefsSessionCompanyIdKey);
    await _prefs.remove(AppConstants.prefsSessionDisplayNameKey);
    await _prefs.remove(AppConstants.prefsSessionRoleKey);
    await _prefs.remove(AppConstants.prefsSessionEmailKey);
  }

  Future<void> saveSession(UserModel user) async {
    await _prefs.setBool(AppConstants.prefsRememberMeKey, true);
    await _prefs.setString(AppConstants.prefsSessionUserIdKey, user.id);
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
