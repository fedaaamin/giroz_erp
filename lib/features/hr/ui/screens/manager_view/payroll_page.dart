import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll/payroll_periods_cubit.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_list_view.dart';


class PayrollPage extends StatelessWidget {
  const PayrollPage({
    super.key,
    this.onHome,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: const ValueKey('hr-payroll-periods'),
      create: (_) => sl<PayrollPeriodsCubit>()..load(),
      child: HrPayrollListView(onHome: onHome, onAvatar: onAvatar),
    );
  }
}
