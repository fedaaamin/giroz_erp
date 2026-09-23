import 'package:dio/dio.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';
import 'package:giroz_erp/features/auth/data/models/login_response_model.dart';
import 'package:giroz_erp/features/auth/data/models/auth_params.dart';
import 'package:giroz_erp/features/auth/data/models/auth_failure.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);

  final ApiClient _client;

  Future<LoginResponseModel> login(AuthParams params) async {
    final username = params.identifier.trim();
    final password = params.password.trim();
    if (username.isEmpty || password.isEmpty) {
      throw const AuthFailureException(AuthFailureCode.emptyFields);
    }

    final companyId = params.companyId.trim();
    try {
      final response = await _client.post<Map<String, dynamic>>(
        ApiConfig.login,
        data: <String, dynamic>{
          'Username': username,
          'Password': password,
          if (params.deviceId != null && params.deviceId!.isNotEmpty)
            'DeviceId': params.deviceId,
          if (params.deviceToken != null && params.deviceToken!.isNotEmpty)
            'DeviceToken': params.deviceToken,
        },
        options: Options(
          headers: {
            if (companyId.isNotEmpty) 'CompanyId': companyId,
          },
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

  Future<LoginResponseModel> refresh(String refreshToken) async {
    try {
      final response = await _client.post<Map<String, dynamic>>(
        ApiConfig.refresh,
        data: {'RefreshToken': refreshToken},
      );
      return _loginFromBody(response.data);
    } on AuthFailureException {
      rethrow;
    } on ApiException catch (e) {
      throw AuthFailureException(AuthFailureCode.network, e.message);
    }
  }

  Future<void> logout({String? deviceId}) async {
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
      (raw) => LoginResponseModel.fromJson(
        Map<String, dynamic>.from(raw as Map),
      ),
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
}
