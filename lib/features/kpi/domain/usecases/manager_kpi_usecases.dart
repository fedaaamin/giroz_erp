import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/domain/repositories/manager_kpi_repository.dart';

class GetManagerKpiEmployees {
  const GetManagerKpiEmployees(this._repository);
  final ManagerKpiRepository _repository;
  Future<List<ManagerKpiEmployee>> call() => _repository.getEmployees();
}

class GetManagerKpiEmployeeById {
  const GetManagerKpiEmployeeById(this._repository);
  final ManagerKpiRepository _repository;
  Future<ManagerKpiEmployee?> call(String id) =>
      _repository.getEmployeeById(id);
}

class GetManagerKpiScore {
  const GetManagerKpiScore(this._repository);
  final ManagerKpiRepository _repository;
  Future<ManagerKpiScore?> call({
    required String employeeId,
    required String scoreId,
  }) =>
      _repository.getScore(employeeId: employeeId, scoreId: scoreId);
}

class UpdateManagerKpiAttribute {
  const UpdateManagerKpiAttribute(this._repository);
  final ManagerKpiRepository _repository;
  Future<ManagerKpiEmployee> call({
    required String employeeId,
    required String scoreId,
    required ManagerKpiAttribute attribute,
  }) =>
      _repository.updateAttribute(
        employeeId: employeeId,
        scoreId: scoreId,
        attribute: attribute,
      );
}

class ConfirmManagerKpiScore {
  const ConfirmManagerKpiScore(this._repository);
  final ManagerKpiRepository _repository;
  Future<ManagerKpiEmployee> call({
    required String employeeId,
    required String scoreId,
  }) =>
      _repository.confirmScore(employeeId: employeeId, scoreId: scoreId);
}
