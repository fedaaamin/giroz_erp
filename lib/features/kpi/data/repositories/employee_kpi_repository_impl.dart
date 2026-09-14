import 'package:giroz_erp/features/hr/data/datasources/hr_remote_datasource.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/domain/repositories/employee_kpi_repository.dart';

class EmployeeKpiRepositoryImpl implements EmployeeKpiRepository {
  EmployeeKpiRepositoryImpl(this._remote);

  final HrRemoteDataSource _remote;

  @override
  Future<List<KpiScoreListItemModel>> getScores() => _remote.getKpiScores();

  @override
  Future<KpiScoreDetailModel> getById(String id) =>
      _remote.getKpiScoreById(id);
}
