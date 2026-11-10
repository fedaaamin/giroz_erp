import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_scores_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/screens/manager_employee_kpis_page.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_employee_card.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_section_title.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiMyScoresSection extends StatelessWidget {
  const ManagerKpiMyScoresSection({
    super.key,
    required this.isDark,
    required this.scheme,
    required this.l10n,
  });

  final bool isDark;
  final ColorScheme scheme;
  final AppLocalizations l10n;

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
    return BlocBuilder<KpiScoresCubit, KpiScoresState>(
      builder: (context, state) {
        final scores = state.items.map(_toManagerScore).toList(growable: false);
        final employee = ManagerKpiEmployee(
          id: state.items.isEmpty ? '' : (state.items.first.employeeId ?? ''),
          name: l10n.myKpis,
          scores: scores,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ManagerKpiSectionTitle(
              title: l10n.myKpis,
              isDark: isDark,
              scheme: scheme,
            ),
            if (state.isLoading && state.items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else if (state.items.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  l10n.noKpisFound,
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ManagerKpiEmployeeCard(
                  employee: employee,
                  isDark: isDark,
                  scheme: scheme,
                  onTap: () => _openCycles(context, state.items),
                ),
              ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}
