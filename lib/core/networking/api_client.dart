import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/auth_interceptor.dart';
import 'package:giroz_erp/core/storage/token_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';


class ApiClient {
  ApiClient({
    required TokenStorage tokenStorage,
    SharedPreferences? prefs,
    UnauthorizedHandler? onUnauthorized,
    Dio? dio,
  })  : _tokenStorage = tokenStorage,
        _authInterceptor = AuthInterceptor(
          tokenStorage: tokenStorage,
          prefs: prefs,
          onUnauthorized: onUnauthorized,
        ),
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: tokenStorage.baseUrl ?? ApiConfig.baseUrl,
                connectTimeout: ApiConfig.connectTimeout,
                receiveTimeout: ApiConfig.receiveTimeout,
                headers: const {
                  'Accept': 'application/json',
                },
              ),
            ) {
    _dio.interceptors.add(_authInterceptor);
    _authInterceptor.attach(_dio);
    if (kDebugMode) {
      _dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
          error: true,
          compact: false,
          maxWidth: 120,
        ),
      );
    }
  }

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final AuthInterceptor _authInterceptor;

  Dio get dio => _dio;
  TokenStorage get tokenStorage => _tokenStorage;

  void setUnauthorizedHandler(UnauthorizedHandler? handler) {
    _authInterceptor.onUnauthorized = handler;
  }

  /// Call right after a successful login (or on app start, once
  /// `TokenStorage.load()` has restored a saved session) so every
  /// subsequent request hits the right database.
  void updateBaseUrl(String baseUrl) {
    final trimmed = baseUrl.trim();
    if (trimmed.isEmpty) return;
    _dio.options.baseUrl = trimmed.endsWith('/') ? trimmed : '$trimmed/';
  }

  Future<Response<T>> get<T>(
      String path, {
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) {
    return _guard(
          () => _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<Response<T>> post<T>(
      String path, {
        Object? data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) {
    final opts = options ?? Options();
    if (data is FormData) {
      // Force boundary — BaseOptions/JSON Content-Type breaks ASP.NET form bind.
      final form = data;
      final headers = Map<String, dynamic>.from(opts.headers ?? {});
      headers[Headers.contentTypeHeader] =
      'multipart/form-data; boundary=${form.boundary}';
      opts.headers = headers;
      opts.contentType = 'multipart/form-data; boundary=${form.boundary}';
    } else {
      opts.contentType ??= Headers.jsonContentType;
    }
    return _guard(
          () => _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: opts,
      ),
    );
  }

  Future<Response<T>> put<T>(
      String path, {
        Object? data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) {
    final opts = options ?? Options();
    if (data is FormData) {
      final form = data;
      final headers = Map<String, dynamic>.from(opts.headers ?? {});
      headers[Headers.contentTypeHeader] =
      'multipart/form-data; boundary=${form.boundary}';
      opts.headers = headers;
      opts.contentType = 'multipart/form-data; boundary=${form.boundary}';
    } else {
      opts.contentType ??= Headers.jsonContentType;
    }
    return _guard(
          () => _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: opts,
      ),
    );
  }

  Future<Response<T>> patch<T>(
      String path, {
        Object? data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) {
    final opts = options ?? Options();
    opts.contentType ??= Headers.jsonContentType;
    return _guard(
          () => _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: opts,
      ),
    );
  }

  Future<Response<T>> delete<T>(
      String path, {
        Object? data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) {
    return _guard(
          () => _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<Response<T>> _guard<T>(Future<Response<T>> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  ApiException _mapDio(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;

    if (data is Map) {
      final message = (data['Message'] ??
          data['message'] ??
          data['title'] ??
          data['Title'] ??
          e.message ??
          '')
          .toString();
      final rawErrors = data['Errors'] ?? data['errors'];
      final errors = <String>[];
      if (rawErrors is List) {
        for (final item in rawErrors) {
          if (item is Map) {
            final msg = (item['Message'] ??
                item['message'] ??
                item['ErrorMessage'] ??
                item['errorMessage'])
                ?.toString();
            if (msg != null && msg.trim().isNotEmpty) {
              errors.add(msg.trim());
              continue;
            }
          }
          errors.add(item.toString());
        }
      } else if (rawErrors is Map) {
        for (final entry in rawErrors.entries) {
          final value = entry.value;
          if (value is List) {
            for (final item in value) {
              errors.add('${entry.key}: $item');
            }
          } else {
            errors.add('${entry.key}: $value');
          }
        }
      }
      return ApiException(
        message: message.isEmpty ? 'Request failed' : message,
        statusCode: status,
        errors: errors,
      );
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return ApiException(
        message: 'Connection timeout',
        statusCode: status,
      );
    }

    if (e.type == DioExceptionType.connectionError) {
      return const ApiException(message: 'No internet connection');
    }

    return ApiException(
      message: e.message ?? 'Unexpected network error',
      statusCode: status,
    );
  }
}