import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/claims/data/models/crm_claim.dart';

class ClaimsRepository {
  ClaimsRepository(this._client);

  final ApiClient _client;

  /// CRM claims for the current auth user + `CompanyId` header company.
  Future<List<CrmClaim>> getCrmClaims() async {
    final res = await _client.get<Map<String, dynamic>>(ApiConfig.claimsCrm);
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Empty CRM claims response');
    }

    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(
          envelope,
          'Empty CRM claims response',
        ),
      );
    }

    final payload = ApiEnvelope.payload(envelope);
    return [
      for (final item in jsonMaps(payload)) CrmClaim.fromJson(item),
    ];
  }
}
