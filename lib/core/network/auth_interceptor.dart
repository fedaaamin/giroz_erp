import 'package:dio/dio.dart';
import 'package:giroz_erp/core/storage/token_storage.dart';

typedef UnauthorizedHandler = Future<void> Function();

/// Injects `Authorization: Bearer <token>` and handles 401.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    this.onUnauthorized,
  }) : _tokenStorage = tokenStorage;

  final TokenStorage _tokenStorage;
  UnauthorizedHandler? onUnauthorized;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokenStorage.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers.putIfAbsent('Accept', () => 'application/json');

    final data = options.data;
    if (data is FormData) {
      // Keep boundary — never strip Content-Type to null here.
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
      final path = err.requestOptions.path.toLowerCase();
      final isAuthCall = path.contains('/api/auth/login') ||
          path.contains('/api/auth/refresh');
      if (!isAuthCall) {
        await _tokenStorage.clear();
        await onUnauthorized?.call();
      }
    }
    handler.next(err);
  }
}
