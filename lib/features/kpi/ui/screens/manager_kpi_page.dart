import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_scores_cubit.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/manager_kpi_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/screens/manager_employee_kpis_page.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_employee_card.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_filter_sheet.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_my_scores_section.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_section_title.dart';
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
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final cubit = sl<ManagerKpiListCubit>();
            cubit.loadFilterLookups();
            cubit.load();
            return cubit;
          },
        ),
        BlocProvider(create: (_) => sl<KpiScoresCubit>()..load()),
      ],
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

  Future<void> _openFilters(BuildContext context) async {
    final cubit = context.read<ManagerKpiListCubit>();
    if (!cubit.state.lookupsLoaded) {
      await cubit.loadFilterLookups(force: true);
    }
    if (!context.mounted) return;
    final state = cubit.state;
    final result = await showModalBottomSheet<ManagerKpiFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: ManagerKpiFilterSheet(
          initialQuery: state.query,
          employeeId: state.employeeId,
          statusId: state.statusId,
          cycleId: state.cycleId,
        ),
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.reset) {
      await cubit.resetFilters();
      return;
    }
    await cubit.applyFilters(
      query: result.query,
      employeeId: result.employeeId,
      statusId: result.statusId,
      cycleId: result.cycleId,
    );
  }

  Future<void> _refreshAll(BuildContext context) async {
    final listCubit = context.read<ManagerKpiListCubit>();
    await Future.wait([
      listCubit.loadFilterLookups(force: true),
      listCubit.load(),
      context.read<KpiScoresCubit>().load(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        BlocBuilder<ManagerKpiListCubit, ManagerKpiListState>(
          buildWhen: (p, n) => p.hasActiveFilters != n.hasActiveFilters,
          builder: (context, state) {
            return HrModuleAppBar(
              onHome: onHome,
              title: l10n.hrKpi,
              onAvatar: onAvatar,
              filterActive: state.hasActiveFilters,
              onFilter: () => _openFilters(context),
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
                        onPressed: () => _refreshAll(context),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                );
              }

              final visible = state.visible;
              return AppPullRefresh(
                onRefresh: () => _refreshAll(context),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(0, 12, 0, 100),
                  children: [
                    ManagerKpiMyScoresSection(
                      isDark: isDark,
                      scheme: scheme,
                      l10n: l10n,
                    ),
                    ManagerKpiSectionTitle(
                      title: l10n.teamKpis,
                      isDark: isDark,
                      scheme: scheme,
                    ),
                    if (visible.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Center(child: Text(l10n.noKpisFound)),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            for (var i = 0; i < visible.length; i++) ...[
                              if (i > 0) const SizedBox(height: 12),
                              ManagerKpiEmployeeCard(
                                employee: visible[i],
                                isDark: isDark,
                                scheme: scheme,
                                onTap: () =>
                                    _openEmployee(context, visible[i]),
                              ),
                            ],
                          ],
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
