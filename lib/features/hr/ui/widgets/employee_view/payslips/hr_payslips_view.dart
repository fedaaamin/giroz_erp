import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll/payslips_cubit.dart';
import 'package:giroz_erp/features/hr/ui/screens/employee_view/employee_payslip_details_page.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_month_filter.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_year_header.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_yearly_card.dart';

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
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            HrPayslipYearHeader(
                              year: state.year ?? DateTime.now().year,
                              onPrev: () {
                                final year =
                                    (state.year ?? DateTime.now().year) - 1;
                                context.read<PayslipsCubit>().load(year: year);
                              },
                              onNext: () {
                                final year =
                                    (state.year ?? DateTime.now().year) + 1;
                                context.read<PayslipsCubit>().load(year: year);
                              },
                            ),
                            const SizedBox(height: 8),
                            HrPayslipMonthFilter(
                              selected: state.month,
                              onChanged: (month) =>
                                  context.read<PayslipsCubit>().setMonth(month),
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
                          ],
                        ),
                      ),
                    ),
                    if (state.items.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text(l10n.noPayslipsFound)),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        sliver: SliverList.separated(
                          itemCount: state.items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = state.items[index];
                            return HrPayslipCard(
                              item: item,
                              money: _money,
                              dateFmt: _date,
                              scheme: scheme,
                              isDark: isDark,
                              l10n: l10n,
                              onTap: () {
                                Navigator.of(context).push(
                                  AppPageRoute<void>(
                                    builder: (_) =>
                                        EmployeePayslipDetailsPage(
                                      payslipId: item.id,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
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
