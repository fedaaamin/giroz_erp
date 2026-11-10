import 'package:dio/dio.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';

class EmployeeKpiRepository {
  EmployeeKpiRepository(this._client);

  final ApiClient _client;

  Future<List<KpiScoreListItemModel>> getScores() async {
    final res = await _client.get<dynamic>(
      ApiConfig.kpiScores,
      options: Options(responseType: ResponseType.json),
    );
    return parseKpiScoresList(res.data);
  }

  Future<KpiScoreDetailModel> getById(String id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.kpiScoreById(id),
    );
    return _requireData(
      res.data,
      KpiScoreDetailModel.fromJson,
      empty: const KpiScoreDetailModel(id: ''),
    );
  }

  Future<void> submitFeedback({
    required String id,
    required String feedback,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.kpiScoreFeedback(id),
      data: {'Feedback': feedback},
    );
    _requireSuccess(res.data);
  }

  void _requireSuccess(Map<String, dynamic>? body) {
    if (body == null) return;
    final envelope = ApiEnvelope.unwrapNestedResult(body);
    final parsed = ApiResponse.fromJson(envelope, (_) => null);
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
  }

  T _requireData<T>(
    Map<String, dynamic>? body,
    T Function(Map<String, dynamic> json) parse, {
    required T empty,
  }) {
    if (body == null) return empty;

    final envelope = ApiEnvelope.unwrapNestedResult(body);
    final parsed = ApiResponse.fromJson(envelope, (raw) {
      if (raw == null) return null;
      if (raw is! Map) return null;
      return parse(Map<String, dynamic>.from(raw));
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data ?? empty;
  }
}
