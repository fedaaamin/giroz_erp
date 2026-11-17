import 'package:dio/dio.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_filter_lookups.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_team_score_update.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/data/repos/kpi_api_response.dart';

class ManagerKpiRepository {
  ManagerKpiRepository(this._client);

  final ApiClient _client;

  Future<List<ManagerKpiEmployee>> getEmployees({
    String? employeeId,
    int? statusId,
    String? cycleId,
    String? search,
  }) async {
    final trimmedEmployeeId = employeeId?.trim();
    final trimmedCycleId = cycleId?.trim();
    final trimmedSearch = search?.trim();
    final res = await _client.get<dynamic>(
      ApiConfig.kpiScoresTeam,
      queryParameters: {
        if (trimmedEmployeeId != null && trimmedEmployeeId.isNotEmpty)
          'EmployeeId': trimmedEmployeeId,
        'StatusId': ?statusId,
        if (trimmedCycleId != null && trimmedCycleId.isNotEmpty)
          'CycleId': trimmedCycleId,
        if (trimmedSearch != null && trimmedSearch.isNotEmpty)
          'Search': trimmedSearch,
      },
      options: Options(responseType: ResponseType.json),
    );
    final scores = parseKpiScoresList(res.data);
    return List.unmodifiable(_groupByEmployee(scores));
  }

  Future<KpiFilterLookups> getFilterLookups() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.kpiScoresFiltersLookup,
    );
    return requireData(
      res.data,
      KpiFilterLookups.fromJson,
      empty: const KpiFilterLookups(),
    );
  }

  Future<KpiScoreDetailModel> getScoreDetail(String id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.kpiScoreTeamById(id),
    );
    return requireData(
      res.data,
      KpiScoreDetailModel.fromJson,
      empty: const KpiScoreDetailModel(id: ''),
    );
  }

  Future<void> saveScoreDetail({
    required String id,
    required bool isDraft,
    required List<KpiTeamScoreAttributeUpdate> attributes,
  }) async {
    final body = KpiTeamScoreUpdateRequest(
      isDraft: isDraft,
      attributes: attributes,
    );
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.kpiScoreTeamById(id),
      data: body.toJson(),
    );
    requireSuccess(res.data);
  }

  Future<void> confirmScoreDetail(String id) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.kpiScoreTeamConfirm(id),
    );
    requireSuccess(res.data);
  }

  List<ManagerKpiEmployee> _groupByEmployee(
    List<KpiScoreListItemModel> scores,
  ) {
    final byEmployeeId = <String, ManagerKpiEmployee>{};

    for (final score in scores) {
      final employeeId = (score.employeeId ?? '').trim();
      if (employeeId.isEmpty) continue;

      final cycle = ManagerKpiScore.fromListItem(score);
      final existing = byEmployeeId[employeeId];
      if (existing == null) {
        byEmployeeId[employeeId] = ManagerKpiEmployee(
          id: employeeId,
          name: (score.employeeName ?? '').trim(),
          scores: [cycle],
        );
        continue;
      }

      byEmployeeId[employeeId] = existing.copyWith(
        scores: [...existing.scores, cycle],
      );
    }

    final employees = byEmployeeId.values.toList(growable: false);
    employees.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return employees;
  }
}
