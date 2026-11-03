import 'package:dio/dio.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/claims/data/claims_response_parser.dart';

class ClaimsRepository {
  ClaimsRepository(this._client);

  final ApiClient _client;

  /// Current user claim codes from `GET /api/claims/User/Claims`.
  Future<Set<String>> getUserClaimCodes() async {
    final res = await _client.get<String>(
      ApiConfig.claimsUserClaims,
      options: Options(
        responseType: ResponseType.plain,
        contentType: Headers.jsonContentType,
      ),
    );
    final body = res.data;
    if (body == null || body.trim().isEmpty) {
      throw const ApiException(message: 'Empty user claims response');
    }
    return parseUserClaimCodes(body);
  }
}
