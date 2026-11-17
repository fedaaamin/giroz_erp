
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll/payslip_detail_cubit.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_details_loaded_content.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayslipDetailsStateBody extends StatelessWidget {
  const HrPayslipDetailsStateBody({
    super.key,
    required this.state,
    required this.l10n,
    required this.isDark,
    required this.scheme,
    required this.money,
    required this.dateFmt,
  });

  final PayslipDetailState state;
  final AppLocalizations l10n;
  final bool isDark;
  final ColorScheme scheme;
  final NumberFormat money;
  final DateFormat dateFmt;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading && state.detail == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.hasError && state.detail == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(state.errorMessage ?? l10n.errorGeneric),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.read<PayslipDetailCubit>().reload(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    final d = state.detail;
    if (d == null) {
      return Center(child: Text(l10n.noPayslipsFound));
    }

    return AppPullRefresh(
      onRefresh: () => context.read<PayslipDetailCubit>().reload(),
      child: HrPayslipDetailsLoadedContent(
        detail: d,
        money: money,
        dateFmt: dateFmt,
        l10n: l10n,
        isDark: isDark,
        scheme: scheme,
      ),
    );
  }
}
