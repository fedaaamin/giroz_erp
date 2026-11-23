import 'package:dio/dio.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/core/storage/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef UnauthorizedHandler = Future<void> Function();

/// Injects `Authorization: Bearer <token>` and handles 401 once.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    SharedPreferences? prefs,
    this.onUnauthorized,
  }) : _tokenStorage = tokenStorage,
       _prefs = prefs;

  final TokenStorage _tokenStorage;
  final SharedPreferences? _prefs;
  UnauthorizedHandler? onUnauthorized;
  Dio? _dio;
  Future<bool>? _refreshing;

  void attach(Dio dio) => _dio = dio;

  /// Prevents 401 storm: many failing calls must not each trigger logout.
  bool _handlingUnauthorized = false;
  Future<void>? _unauthorizedJob;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final skipAuth = options.extra['skipAuth'] == true;
    final token = _tokenStorage.accessToken;
    if (!skipAuth && token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers.putIfAbsent('Accept', () => 'application/json');

    final path = options.uri.path.toLowerCase();
    final currentCompany =
        options.headers['CompanyId']?.toString().trim() ?? '';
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
      options.contentType = 'multipart/form-data; boundary=${data.boundary}';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (!_shouldRefresh(err)) {
      if (_isSessionExpired(err)) await _handleUnauthorized();
      handler.next(err);
      return;
    }
    final refreshed = await _refreshTokens();
    if (!refreshed) {
      await _handleUnauthorized();
      handler.next(err);
      return;
    }
    try {
      handler.resolve(await _retry(err.requestOptions));
    } on DioException catch (retryError) {
      if (_isSessionExpired(retryError)) await _handleUnauthorized();
      handler.next(retryError);
    }
  }

  bool _shouldRefresh(DioException err) {
    if (err.response?.statusCode != 401) return false;
    if (_isAuthPath(err.requestOptions.uri.path)) return false;
    if (err.requestOptions.extra['retried'] == true) return false;
    final refreshToken = _tokenStorage.refreshToken?.trim() ?? '';
    return refreshToken.isNotEmpty && _dio != null;
  }

  bool _isSessionExpired(DioException err) {
    if (err.response?.statusCode != 401) return false;
    return !_isAuthPath(err.requestOptions.uri.path);
  }

  bool _isAuthPath(String path) {
    final value = path.toLowerCase();
    return value.contains('/api/auth/login') ||
        value.contains('/api/auth/refresh') ||
        value.contains('/api/auth/logout');
  }

  Future<bool> _refreshTokens() {
    final current = _refreshing;
    if (current != null) return current;
    final job = _postRefresh();
    _refreshing = job;
    return job.whenComplete(() => _refreshing = null);
  }

  Future<bool> _postRefresh() async {
    final refreshToken = _tokenStorage.refreshToken?.trim() ?? '';
    final dio = _dio;
    if (refreshToken.isEmpty || dio == null) return false;
    try {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConfig.refresh,
        data: {'RefreshToken': refreshToken},
        options: Options(extra: const {'skipAuth': true}),
      );
      return await _saveRefreshed(response.data, refreshToken);
    } on DioException {
      return false;
    }
  }

  Future<bool> _saveRefreshed(
    Map<String, dynamic>? body,
    String previous,
  ) async {
    final tokens = _tokensFrom(body, previous);
    if (tokens == null) return false;
    await _tokenStorage.save(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
      expiresAt: tokens.expiresAt,
      baseUrl: tokens.baseUrl,
      persist: _prefs?.getBool(AppConstants.prefsRememberMeKey) ?? true,
    );
    final baseUrl = tokens.baseUrl?.trim() ?? '';
    if (baseUrl.isNotEmpty) {
      _dio?.options.baseUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    }
    return true;
  }

  _RefreshedTokens? _tokensFrom(Map<String, dynamic>? body, String previous) {
    if (body == null) return null;
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) return null;
    final data = jsonMap(ApiEnvelope.payload(envelope));
    if (data == null) return null;
    final accessToken = jsonText(jsonAt(data, 'Token'));
    if (accessToken.isEmpty) return null;
    final nextRefresh = jsonText(jsonAt(data, 'RefreshToken'));
    final baseUrl = jsonText(jsonAt(data, 'BaseUrl'));
    return _RefreshedTokens(
      accessToken: accessToken,
      refreshToken: nextRefresh.isEmpty ? previous : nextRefresh,
      expiresAt: jsonDate(jsonAt(data, 'ExpiresAt')),
      baseUrl: baseUrl.isEmpty ? null : baseUrl,
    );
  }

  Future<Response<dynamic>> _retry(RequestOptions request) {
    final dio = _dio;
    if (dio == null) {
      throw DioException(requestOptions: request, message: 'No client');
    }
    request.extra['retried'] = true;
    request.headers['Authorization'] = 'Bearer ${_tokenStorage.accessToken}';
    return dio.fetch(request);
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

class _RefreshedTokens {
  const _RefreshedTokens({
    required this.accessToken,
    required this.refreshToken,
    this.expiresAt,
    this.baseUrl,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime? expiresAt;
  final String? baseUrl;
}

String _cultureHeader(String? raw) {
  if (raw == null || raw.isEmpty) return 'en';
  return raw.toLowerCase().startsWith('ar') ? 'ar' : 'en';
}
