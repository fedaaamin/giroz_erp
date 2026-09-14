import 'package:giroz_erp/features/kpi/domain/entities/kpi_score_models.dart';

abstract class EmployeeKpiRepository {
  Future<List<KpiScoreListItemModel>> getScores();

  Future<KpiScoreDetailModel> getById(String id);
}
