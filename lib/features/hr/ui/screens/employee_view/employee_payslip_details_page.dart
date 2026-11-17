import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll/payslip_detail_cubit.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_details_view.dart';


class EmployeePayslipDetailsPage extends StatelessWidget {
  const EmployeePayslipDetailsPage({super.key, required this.payslipId});

  final int payslipId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PayslipDetailCubit>()..load(payslipId),
      child: const HrPayslipDetailsView(),
    );
  }
}
