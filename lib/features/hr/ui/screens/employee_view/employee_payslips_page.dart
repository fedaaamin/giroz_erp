import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll/payslips_cubit.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslips_view.dart';


class EmployeePayslipsPage extends StatelessWidget {
  const EmployeePayslipsPage({
    super.key,
    this.onHome,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PayslipsCubit>()..load(),
      child: HrPayslipsView(onHome: onHome, onAvatar: onAvatar),
    );
  }
}
