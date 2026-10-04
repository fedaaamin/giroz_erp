import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll_periods_cubit.dart';
import 'package:giroz_erp/features/hr/ui/screens/payroll_period_details_page.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:giroz_erp/features/hr/ui/widgets/payroll/hr_payroll_widgets.dart';


class HrPayrollListView extends StatelessWidget {
  const HrPayrollListView({super.key, this.onHome, this.onAvatar});

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  static final _money = NumberFormat('#,##0.###');
  static final _date = DateFormat('M/d/yyyy');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        HrModuleAppBar(
          onHome: onHome,
          title: l10n.payroll,
          onAvatar: onAvatar,
        ),
        Expanded(
          child: BlocBuilder<PayrollPeriodsCubit, PayrollPeriodsState>(
            builder: (context, state) {
              if (state.isLoading && state.periods.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.status == PayrollPeriodsStatus.failure &&
                  state.periods.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.errorMessage ?? l10n.errorGeneric),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () =>
                            context.read<PayrollPeriodsCubit>().load(),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                );
              }

              final latestId = state.latestPeriodId;
              final visible = state.visible;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                    child: TextField(
                      onChanged: context.read<PayrollPeriodsCubit>().setQuery,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l10n.searchPayroll,
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: isDark
                            ? scheme.surfaceContainerHigh
                            : Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: scheme.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: scheme.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: AppPullRefresh(
                      onRefresh: () =>
                          context.read<PayrollPeriodsCubit>().load(),
                      child: visible.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.sizeOf(context).height * 0.25,
                                ),
                                Center(
                                  child: Text(
                                    state.query.trim().isEmpty
                                        ? l10n.noPayrollFound
                                        : l10n.noSearchResults,
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  const EdgeInsets.fromLTRB(16, 12, 16, 28),
                              itemCount: visible.length,
                              separatorBuilder: (_, index) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, i) {
                                final p = visible[i];
                                final isLatest = p.id == latestId;
                                return HrPayrollPeriodCard(
                                  period: p,
                                  isLatest: isLatest,
                                  money: _money,
                                  dateFmt: _date,
                                  isDark: isDark,
                                  scheme: scheme,
                                  onTap: () async {
                                    await Navigator.of(context).push(
                                      AppPageRoute<void>(
                                        builder: (_) =>
                                            PayrollPeriodDetailsPage(
                                          periodId: p.id,
                                        ),
                                      ),
                                    );
                                    if (context.mounted) {
                                      context
                                          .read<PayrollPeriodsCubit>()
                                          .load();
                                    }
                                  },
                                );
                              },
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
