import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_employee_cycles_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_my_kpi_cycles_body.dart';

/// Manager opening own KPI cycles (self / feedback path).
class ManagerMyKpiCyclesPage extends StatelessWidget {
  const ManagerMyKpiCyclesPage({
    super.key,
    required this.employeeName,
    required this.scores,
  });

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
      child: ManagerMyKpiCyclesBody(employeeName: employeeName),
    );
  }
}
