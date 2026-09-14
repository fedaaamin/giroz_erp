import 'package:giroz_erp/features/kpi/domain/entities/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/domain/repositories/employee_kpi_repository.dart';

class GetKpiScores {
  const GetKpiScores(this._repository);
  final EmployeeKpiRepository _repository;
  Future<List<KpiScoreListItemModel>> call() => _repository.getScores();
}

class GetKpiScoreDetail {
  const GetKpiScoreDetail(this._repository);
  final EmployeeKpiRepository _repository;
  Future<KpiScoreDetailModel> call(String id) => _repository.getById(id);
}
