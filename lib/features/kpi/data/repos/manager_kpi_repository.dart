import 'package:dio/dio.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_filter_lookups.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_team_score_update.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';

class ManagerKpiRepository {
  ManagerKpiRepository(this._client);

  final ApiClient _client;
  List<ManagerKpiEmployee> _employees = const [];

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
    final grouped = _groupByEmployee(scores);
    _employees = grouped;
    return List.unmodifiable(grouped);
  }

  Future<KpiFilterLookups> getFilterLookups() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.kpiScoresFiltersLookup,
    );
    return _requireData(
      res.data,
      KpiFilterLookups.fromJson,
      empty: const KpiFilterLookups(),
    );
  }

  Future<KpiScoreDetailModel> getScoreDetail(String id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.kpiScoreTeamById(id),
    );
    return _requireData(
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
    _requireSuccess(res.data);
  }

  Future<void> confirmScoreDetail(String id) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.kpiScoreTeamConfirm(id),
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

  Future<ManagerKpiEmployee?> getEmployeeById(String id) async {
    for (final employee in _employees) {
      if (employee.id == id) return employee;
    }
    return null;
  }

  Future<ManagerKpiScore?> getScore({
    required String employeeId,
    required String scoreId,
  }) async {
    final employee = await getEmployeeById(employeeId);
    if (employee == null) return null;
    for (final score in employee.scores) {
      if (score.id == scoreId) return score;
    }
    return null;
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

  Future<ManagerKpiEmployee> updateAttribute({
    required String employeeId,
    required String scoreId,
    required ManagerKpiAttribute attribute,
  }) async {
    throw UnsupportedError('Team KPI attribute update not wired yet');
  }

  Future<ManagerKpiEmployee> confirmScore({
    required String employeeId,
    required String scoreId,
  }) async {
    throw UnsupportedError('Team KPI confirm not wired yet');
  }

  List<ManagerKpiEmployee> _groupByEmployee(
    List<KpiScoreListItemModel> scores,
  ) {
    final byEmployeeId = <String, ManagerKpiEmployee>{};

    for (final score in scores) {
      final employeeId = (score.employeeId ?? '').trim();
      if (employeeId.isEmpty) continue;

      final cycle = _toManagerScore(score);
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

  ManagerKpiScore _toManagerScore(KpiScoreListItemModel item) {
    final start = item.cycleStartDate ?? DateTime.fromMillisecondsSinceEpoch(0);
    final end = item.cycleEndDate ?? start;
    return ManagerKpiScore(
      id: item.id,
      name: item.statusName ?? '',
      startDate: start,
      endDate: end,
      statusName: item.statusName ?? '',
      totalScore: item.totalScore,
      totalEmployeeScore: item.employeeScore,
      totalManagerScore: item.managerScore,
      confirmed: (item.statusName ?? '').toLowerCase() == 'confirmed',
      categories: const [],
    );
  }
}
