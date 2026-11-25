import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/networking/api_client.dart';

String? taskAttachmentUrl(String path) {
  final raw = path.trim();
  if (raw.isEmpty) return null;
  if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;

  final root = ApiConfig.taskFilesBaseUrl.endsWith('/')
      ? ApiConfig.taskFilesBaseUrl.substring(
          0,
          ApiConfig.taskFilesBaseUrl.length - 1,
        )
      : ApiConfig.taskFilesBaseUrl;
  final relative = raw.startsWith('/') ? raw : '/$raw';
  return '$root$relative';
}

Map<String, String> taskAttachmentHeaders() {
  final storage = sl<ApiClient>().tokenStorage;
  final headers = <String, String>{};
  final token = storage.accessToken;
  if (token != null && token.isNotEmpty) {
    headers['Authorization'] = 'Bearer $token';
  }
  final companyId = storage.companyId;
  if (companyId != null && companyId.isNotEmpty) {
    headers['CompanyId'] = companyId;
  }
  return headers;
}
