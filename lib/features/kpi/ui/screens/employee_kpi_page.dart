import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_scores_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/screens/manager_employee_kpis_page.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_employee_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Employee HR KPI tab — one card → all cycles from `GET /api/kpi-scores`.
class EmployeeKpiPage extends StatelessWidget {
  const EmployeeKpiPage({
    super.key,
    this.onHome,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<KpiScoresCubit>()..load(),
      child: _EmployeeKpiView(onHome: onHome, onAvatar: onAvatar),
    );
  }
}

class _EmployeeKpiView extends StatelessWidget {
  const _EmployeeKpiView({this.onHome, this.onAvatar});

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  ManagerKpiScore _toManagerScore(KpiScoreListItemModel item) {
    final start =
        item.cycleStartDate ?? DateTime.fromMillisecondsSinceEpoch(0);
    final end = item.cycleEndDate ?? start;
    return ManagerKpiScore(
      id: item.id,
      name: item.statusName ?? '',
      startDate: start,
      endDate: end,
      statusName: item.statusName ?? '',
      totalScore: item.totalScore,
      totalEmployeeScore: item.employeeScore,
      totalManagerScore: item.managerScore,
      confirmed: (item.statusName ?? '').toLowerCase() == 'confirmed',
    );
  }

  Future<void> _openCycles(
    BuildContext context,
    List<KpiScoreListItemModel> items,
    AppLocalizations l10n,
  ) async {
    final scores = items.map(_toManagerScore).toList(growable: false);
    final employeeId = items.first.employeeId ?? '';
    final employeeName = items.first.employeeName?.trim().isNotEmpty == true
        ? items.first.employeeName!.trim()
        : l10n.myKpis;

    await Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => ManagerEmployeeKpisPage(
          employeeId: employeeId,
          employeeName: employeeName,
          scores: scores,
          isMyScores: true,
        ),
      ),
    );
    if (!context.mounted) return;
    await context.read<KpiScoresCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        HrModuleAppBar(
          onHome: onHome,
          title: l10n.kpi,
          onAvatar: onAvatar,
        ),
        Expanded(
          child: BlocBuilder<KpiScoresCubit, KpiScoresState>(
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
                        onPressed: () => context.read<KpiScoresCubit>().load(),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                );
              }
              if (state.items.isEmpty) {
                return Center(child: Text(l10n.noKpisFound));
              }

              final scores =
                  state.items.map(_toManagerScore).toList(growable: false);
              final employee = ManagerKpiEmployee(
                id: state.items.first.employeeId ?? '',
                name: l10n.myKpis,
                scores: scores,
              );

              return AppPullRefresh(
                onRefresh: () => context.read<KpiScoresCubit>().load(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  children: [
                    ManagerKpiEmployeeCard(
                      employee: employee,
                      isDark: isDark,
                      scheme: scheme,
                      onTap: () => _openCycles(context, state.items, l10n),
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
