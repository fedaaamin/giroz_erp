import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/manager_kpi_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/screens/manager_employee_kpis_page.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_employee_card.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_search_panel.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiPage extends StatelessWidget {
  const ManagerKpiPage({
    super.key,
    this.onHome,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ManagerKpiListCubit>()..load(),
      child: _ListView(onHome: onHome, onAvatar: onAvatar),
    );
  }
}

class _ListView extends StatelessWidget {
  const _ListView({this.onHome, this.onAvatar});

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  Future<void> _openEmployee(
    BuildContext context,
    ManagerKpiEmployee emp,
  ) async {
    await Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => ManagerEmployeeKpisPage(
          employeeId: emp.id,
          employeeName: emp.name,
          scores: emp.scores,
        ),
      ),
    );
    if (!context.mounted) return;
    await context.read<ManagerKpiListCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        BlocBuilder<ManagerKpiListCubit, ManagerKpiListState>(
          buildWhen: (p, n) => p.searchOpen != n.searchOpen,
          builder: (context, state) {
            return HrModuleAppBar(
              onHome: onHome,
              title: l10n.hrKpi,
              onAvatar: onAvatar,
              searchActive: state.searchOpen,
              onSearch: () =>
                  context.read<ManagerKpiListCubit>().toggleSearch(),
            );
          },
        ),
        Expanded(
          child: BlocBuilder<ManagerKpiListCubit, ManagerKpiListState>(
            builder: (context, state) {
              if (state.isLoading && state.employees.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.status == ManagerKpiListStatus.failure &&
                  state.employees.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.errorMessage ?? l10n.errorGeneric),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () =>
                            context.read<ManagerKpiListCubit>().load(),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                );
              }

              final visible = state.visible;
              return Column(
                children: [
                  if (state.searchOpen)
                    ManagerKpiSearchPanel(
                      state: state,
                      isDark: isDark,
                      scheme: scheme,
                      l10n: l10n,
                    ),
                  Expanded(
                    child: AppPullRefresh(
                      onRefresh: () =>
                          context.read<ManagerKpiListCubit>().load(),
                      child: visible.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.sizeOf(context).height * 0.3,
                                ),
                                Center(child: Text(l10n.noKpisFound)),
                              ],
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                100,
                              ),
                              itemCount: visible.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, i) {
                                final emp = visible[i];
                                return ManagerKpiEmployeeCard(
                                  employee: emp,
                                  isDark: isDark,
                                  scheme: scheme,
                                  onTap: () => _openEmployee(context, emp),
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
