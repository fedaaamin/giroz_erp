import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll/payroll_detail_cubit.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_employee_line_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_period_hero_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_soft_tones.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayrollPeriodDetailView extends StatelessWidget {
  const HrPayrollPeriodDetailView({super.key});

  static final _money = NumberFormat('#,##0.###');
  static final _date = DateFormat('M/d/yyyy');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<PayrollDetailCubit, PayrollDetailState>(
      builder: (context, state) {
        final period = state.period;
        return Scaffold(
          backgroundColor: isDark ? scheme.surface : const Color(0xFFF6F8FB),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: Text(
              period?.name ?? l10n.payroll,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: isDark ? scheme.onSurface : const Color(0xFF3A4658),
              ),
            ),
          ),
          body: state.isLoading && period == null
              ? const Center(child: CircularProgressIndicator())
              : period == null
                  ? Center(
                      child: Text(state.errorMessage ?? l10n.errorGeneric),
                    )
                  : CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                HrPayrollPeriodHeroCard(
                                  period: period,
                                  money: _money,
                                  dateFmt: _date,
                                  l10n: l10n,
                                  scheme: scheme,
                                  isDark: isDark,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  '${l10n.employees}  ·  ${period.lines.length}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? scheme.onSurface
                                        : HrPayrollSoftTones.ink,
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                          sliver: SliverList.separated(
                            itemCount: period.lines.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              return HrPayrollEmployeeLineCard(
                                line: period.lines[index],
                                money: _money,
                                l10n: l10n,
                                isDark: isDark,
                                scheme: scheme,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
        );
      },
    );
  }
}
