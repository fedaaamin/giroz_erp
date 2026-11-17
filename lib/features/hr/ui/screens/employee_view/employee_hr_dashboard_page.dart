import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employee_dashboard_cubit.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/hr_employee_dashboard_view.dart';

/// Employee HR dashboard — check-in/out + summary (API-backed).
class EmployeeHrDashboardPage extends StatelessWidget {
  const EmployeeHrDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<EmployeeDashboardCubit>()..load(),
      child: const HrEmployeeHrDashboardView(),
    );
  }
}
