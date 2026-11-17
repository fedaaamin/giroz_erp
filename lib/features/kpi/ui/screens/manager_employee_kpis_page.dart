import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_employee_cycles_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_employee_kpis_body.dart';

/// Cycles list for one team employee (manager review path).
class ManagerEmployeeKpisPage extends StatelessWidget {
  const ManagerEmployeeKpisPage({
    super.key,
    required this.employeeId,
    required this.employeeName,
    required this.scores,
  });

  final String employeeId;
  final String employeeName;
  final List<ManagerKpiScore> scores;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => KpiEmployeeCyclesCubit(
        employeeRepository: sl(),
        managerRepository: sl(),
        initialScores: scores,
      ),
      child: ManagerEmployeeKpisBody(
        employeeId: employeeId,
        employeeName: employeeName,
      ),
    );
  }
}
