import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employees_cubit.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/employees/hr_employees_view.dart';


class EmployeesPage extends StatelessWidget {
  const EmployeesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: const ValueKey('hr-employees-cubit'),
      create: (_) {
        final cubit = sl<EmployeesCubit>();
        cubit.loadFilterLookups();
        cubit.load();
        return cubit;
      },
      child: const HrEmployeesView(),
    );
  }
}
