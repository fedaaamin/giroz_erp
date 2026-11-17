import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll/payroll_detail_cubit.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_period_detail_view.dart';


class PayrollPeriodDetailsPage extends StatelessWidget {
  const PayrollPeriodDetailsPage({super.key, required this.periodId});

  final String periodId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PayrollDetailCubit>()..load(periodId),
      child: const HrPayrollPeriodDetailView(),
    );
  }
}
