import 'package:dio/dio.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/data/repos/kpi_api_response.dart';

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
    return requireData(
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
    requireSuccess(res.data);
  }
}
