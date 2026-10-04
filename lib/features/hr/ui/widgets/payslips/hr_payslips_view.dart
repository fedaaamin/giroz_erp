import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payslips_cubit.dart';
import 'package:giroz_erp/features/hr/ui/screens/employee_payslip_details_page.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:giroz_erp/features/hr/ui/widgets/payslips/hr_payslips_widgets.dart';


class HrPayslipsView extends StatelessWidget {
  const HrPayslipsView({super.key, this.onHome, this.onAvatar});

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  static final _money = NumberFormat('#,##0.##');
  static final _date = DateFormat('d MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        HrModuleAppBar(
          onHome: onHome,
          title: l10n.payslips,
          onAvatar: onAvatar,
        ),
        Expanded(
          child: BlocBuilder<PayslipsCubit, PayslipsState>(
            builder: (context, state) {
              if (state.isLoading && state.items.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.hasError && state.items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.errorMessage ?? l10n.errorGeneric),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => context.read<PayslipsCubit>().load(),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                );
              }

              return AppPullRefresh(
                onRefresh: () => context.read<PayslipsCubit>().load(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  children: [
                    HrPayslipYearHeader(
                      year: state.year ?? DateTime.now().year,
                      onPrev: () {
                        final y = (state.year ?? DateTime.now().year) - 1;
                        context.read<PayslipsCubit>().load(year: y);
                      },
                      onNext: () {
                        final y = (state.year ?? DateTime.now().year) + 1;
                        context.read<PayslipsCubit>().load(year: y);
                      },
                    ),
                    const SizedBox(height: 8),
                    HrPayslipMonthFilter(
                      selected: state.month,
                      onChanged: (m) =>
                          context.read<PayslipsCubit>().setMonth(m),
                    ),
                    if (state.yearly != null) ...[
                      const SizedBox(height: 12),
                      HrPayslipYearlyCard(
                        yearly: state.yearly!,
                        money: _money,
                        l10n: l10n,
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      l10n.payslipHistory,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (state.items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 40),
                        child: Center(child: Text(l10n.noPayslipsFound)),
                      )
                    else
                      for (var i = 0; i < state.items.length; i++) ...[
                        if (i > 0) const SizedBox(height: 12),
                        HrPayslipCard(
                          item: state.items[i],
                          money: _money,
                          dateFmt: _date,
                          scheme: scheme,
                          isDark: isDark,
                          l10n: l10n,
                          onTap: () {
                            Navigator.of(context).push(
                              AppPageRoute<void>(
                                builder: (_) => EmployeePayslipDetailsPage(
                                  payslipId: state.items[i].id,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
