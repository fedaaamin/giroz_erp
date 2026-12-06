import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/company_config/data/models/company_configuration.dart';
import 'package:giroz_erp/features/company_config/data/models/company_modules.dart';

class CompanyConfigRepository {
  CompanyConfigRepository(this._client);

  final ApiClient _client;

  /// `GET /api/auth/company/configurations`. `CompanyId` comes from the auth interceptor.
  Future<CompanyConfiguration> getCompanyConfiguration() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.companyConfigurations,
    );
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Empty company configuration response');
    }
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(
          envelope,
          'Empty company configuration response',
        ),
      );
    }
    final payload = ApiEnvelope.payload(envelope);
    if (payload is! Map) {
      throw const ApiException(message: 'Empty company configuration response');
    }
    return CompanyConfiguration.fromJson(Map<String, dynamic>.from(payload));
  }

  Future<CompanyModules> getCompanyModules() async {
    final configuration = await getCompanyConfiguration();
    return configuration.modules;
  }
}
