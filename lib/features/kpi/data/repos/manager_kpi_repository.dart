import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';

abstract class ManagerKpiRepository {
  Future<List<ManagerKpiEmployee>> getEmployees();

  Future<ManagerKpiEmployee?> getEmployeeById(String id);

  Future<ManagerKpiScore?> getScore({
    required String employeeId,
    required String scoreId,
  });

  Future<ManagerKpiEmployee> updateAttribute({
    required String employeeId,
    required String scoreId,
    required ManagerKpiAttribute attribute,
  });

  Future<ManagerKpiEmployee> confirmScore({
    required String employeeId,
    required String scoreId,
  });
}
