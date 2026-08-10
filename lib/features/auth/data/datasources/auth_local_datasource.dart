import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/features/auth/data/models/user_model.dart';
import 'package:giroz_erp/features/auth/domain/entities/auth_params.dart';
import 'package:giroz_erp/features/auth/domain/failures/auth_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthLocalDataSource {
  AuthLocalDataSource(this._prefs);

  final SharedPreferences _prefs;
  static const Duration _mockDelay = Duration(seconds: 1);

  Future<UserModel> login(AuthParams params) async {
    await Future<void>.delayed(_mockDelay);

    final identifier = params.identifier.trim();
    final password = params.password.trim();
    final companyId = params.companyId.trim();

    if (identifier.isEmpty || password.isEmpty || companyId.isEmpty) {
      throw const AuthFailureException(AuthFailureCode.emptyFields);
    }

    final user = UserModel(
      id: 'u_${companyId.toLowerCase()}_${identifier.hashCode.abs()}',
      identifier: identifier,
      companyId: companyId,
      displayName: identifier.contains('@')
          ? identifier.split('@').first
          : identifier,
    );

    if (params.rememberMe) {
      await _saveSession(user);
    } else {
      await clearSession();
    }

    return user;
  }

  Future<UserModel?> restoreSession() async {
    final remember = _prefs.getBool(AppConstants.prefsRememberMeKey) ?? false;
    if (!remember) return null;

    final id = _prefs.getString(AppConstants.prefsSessionUserIdKey);
    final identifier = _prefs.getString(AppConstants.prefsSessionIdentifierKey);
    final companyId = _prefs.getString(AppConstants.prefsSessionCompanyIdKey);
    final displayName =
        _prefs.getString(AppConstants.prefsSessionDisplayNameKey);

    if (id == null ||
        identifier == null ||
        companyId == null ||
        displayName == null) {
      return null;
    }

    return UserModel(
      id: id,
      identifier: identifier,
      companyId: companyId,
      displayName: displayName,
    );
  }

  Future<void> clearSession() async {
    await _prefs.remove(AppConstants.prefsRememberMeKey);
    await _prefs.remove(AppConstants.prefsSessionUserIdKey);
    await _prefs.remove(AppConstants.prefsSessionIdentifierKey);
    await _prefs.remove(AppConstants.prefsSessionCompanyIdKey);
    await _prefs.remove(AppConstants.prefsSessionDisplayNameKey);
  }

  Future<void> _saveSession(UserModel user) async {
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
  }
}
