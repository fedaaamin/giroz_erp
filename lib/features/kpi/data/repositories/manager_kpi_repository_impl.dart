import 'package:giroz_erp/features/kpi/data/datasources/manager_kpi_local_datasource.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/domain/repositories/manager_kpi_repository.dart';

class ManagerKpiRepositoryImpl implements ManagerKpiRepository {
  ManagerKpiRepositoryImpl(this._local);

  final ManagerKpiLocalDataSource _local;

  @override
  Future<List<ManagerKpiEmployee>> getEmployees() => _local.getEmployees();

  @override
  Future<ManagerKpiEmployee?> getEmployeeById(String id) =>
      _local.getEmployeeById(id);

  @override
  Future<ManagerKpiScore?> getScore({
    required String employeeId,
    required String scoreId,
  }) =>
      _local.getScore(employeeId: employeeId, scoreId: scoreId);

  @override
  Future<ManagerKpiEmployee> updateAttribute({
    required String employeeId,
    required String scoreId,
    required ManagerKpiAttribute attribute,
  }) =>
      _local.updateAttribute(
        employeeId: employeeId,
        scoreId: scoreId,
        attribute: attribute,
      );

  @override
  Future<ManagerKpiEmployee> confirmScore({
    required String employeeId,
    required String scoreId,
  }) =>
      _local.confirmScore(employeeId: employeeId, scoreId: scoreId);
}
