import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/network/api_client.dart';
import 'package:giroz_erp/core/network/api_exception.dart';
import 'package:giroz_erp/core/network/api_response.dart';
import 'package:giroz_erp/features/auth/data/models/login_response_model.dart';
import 'package:giroz_erp/features/auth/domain/entities/auth_params.dart';
import 'package:giroz_erp/features/auth/domain/failures/auth_failure.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);

  final ApiClient _client;

  Future<LoginResponseModel> login(AuthParams params) async {
    final username = params.identifier.trim();
    final password = params.password.trim();
    if (username.isEmpty || password.isEmpty) {
      throw const AuthFailureException(AuthFailureCode.emptyFields);
    }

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
      );

      final body = response.data;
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
          parsed.message.isEmpty ? null : parsed.message,
        );
      }

      if (parsed.data!.token.isEmpty) {
        throw const AuthFailureException(AuthFailureCode.unknown);
      }

      return parsed.data!;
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
      final body = response.data;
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
        throw const AuthFailureException(AuthFailureCode.invalidCredentials);
      }
      return parsed.data!;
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
}
