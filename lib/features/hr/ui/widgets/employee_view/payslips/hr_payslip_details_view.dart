import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll/payslip_detail_cubit.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_details_state_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayslipDetailsView extends StatelessWidget {
  const HrPayslipDetailsView({super.key});

  static final _money = NumberFormat('#,##0.##');
  static final _date = DateFormat('d MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? scheme.surface : const Color(0xFFF3F6FB),
      appBar: AppBar(
        backgroundColor: isDark ? scheme.surface : Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          l10n.payslipDetails,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: isDark ? scheme.onSurface : AppColors.secondary,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<PayslipDetailCubit, PayslipDetailState>(
        builder: (context, state) {
          return HrPayslipDetailsStateBody(
            state: state,
            l10n: l10n,
            isDark: isDark,
            scheme: scheme,
            money: _money,
            dateFmt: _date,
          );
        },
      ),
    );
  }
}
