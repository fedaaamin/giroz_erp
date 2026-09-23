import 'package:dio/dio.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/core/storage/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef UnauthorizedHandler = Future<void> Function();

/// Injects `Authorization: Bearer <token>` and handles 401 once.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    SharedPreferences? prefs,
    this.onUnauthorized,
  })  : _tokenStorage = tokenStorage,
        _prefs = prefs;

  final TokenStorage _tokenStorage;
  final SharedPreferences? _prefs;
  UnauthorizedHandler? onUnauthorized;

  /// Prevents 401 storm: many failing calls must not each trigger logout.
  bool _handlingUnauthorized = false;
  Future<void>? _unauthorizedJob;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokenStorage.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers.putIfAbsent('Accept', () => 'application/json');

    final path = options.uri.path.toLowerCase();
    final currentCompany = options.headers['CompanyId']?.toString() ?? '';
    if (!path.contains('/api/auth/login') && currentCompany.isEmpty) {
      final savedCompany = _tokenStorage.companyId;
      options.headers['CompanyId'] =
          savedCompany != null && savedCompany.isNotEmpty
          ? savedCompany
          : ApiConfig.defaultCompanyId;
    }
    options.headers['X-Culture'] = _cultureHeader(
      _prefs?.getString(AppConstants.prefsLocaleKey),
    );

    final data = options.data;
    if (data is FormData) {
      options.headers[Headers.contentTypeHeader] =
          'multipart/form-data; boundary=${data.boundary}';
      options.contentType =
          'multipart/form-data; boundary=${data.boundary}';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final path = err.requestOptions.uri.path.toLowerCase();
      final skip = path.contains('/api/auth/login') ||
          path.contains('/api/auth/refresh') ||
          path.contains('/api/auth/logout');
      if (!skip) {
        await _handleUnauthorized();
      }
    }
    handler.next(err);
  }

  Future<void> _handleUnauthorized() {
    if (_handlingUnauthorized) {
      return _unauthorizedJob ?? Future.value();
    }
    _handlingUnauthorized = true;
    _unauthorizedJob = () async {
      try {
        await _tokenStorage.clear();
        await onUnauthorized?.call();
      } finally {
        // Keep lock until next successful login sets a token again.
        // Reset only if still no token (session ended).
        if (_tokenStorage.accessToken == null ||
            _tokenStorage.accessToken!.isEmpty) {
          // Stay locked briefly so in-flight 401s don't re-fire logout.
          await Future<void>.delayed(const Duration(milliseconds: 400));
        }
        _handlingUnauthorized = false;
        _unauthorizedJob = null;
      }
    }();
    return _unauthorizedJob!;
  }
}

String _cultureHeader(String? raw) {
  if (raw == null || raw.isEmpty) return 'en';
  return raw.toLowerCase().startsWith('ar') ? 'ar' : 'en';
}
