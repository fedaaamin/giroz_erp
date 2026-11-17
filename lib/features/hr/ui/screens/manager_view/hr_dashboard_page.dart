import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/logic/cubit/dashboard/hr_dashboard_cubit.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_dashboard_view.dart';

class HrDashboardPage extends StatelessWidget {
  const HrDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HrDashboardCubit>()..load(),
      child: const HrDashboardView(),
    );
  }
}
