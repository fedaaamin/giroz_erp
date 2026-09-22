import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_score_summary_row.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ManagerKpiScoreSummaryCard extends StatelessWidget {
  const ManagerKpiScoreSummaryCard({
    super.key,
    required this.score,
    required this.dateFmt,
    required this.l10n,
    required this.isDark,
    required this.scheme,
  });

  final ManagerKpiScore score;
  final DateFormat dateFmt;
  final AppLocalizations l10n;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final range =
        '${dateFmt.format(score.startDate)} - ${dateFmt.format(score.endDate)}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : AppColors.backgroundDeep,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.summary,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          ManagerKpiScoreSummaryRow(
            label: l10n.status,
            value: score.statusName,
            isDark: isDark,
            scheme: scheme,
          ),
          ManagerKpiScoreSummaryRow(
            label: l10n.total,
            value: '${score.totalScore ?? '—'}',
            isDark: isDark,
            scheme: scheme,
          ),
          ManagerKpiScoreSummaryRow(
            label: l10n.employeeScore,
            value: '${score.totalEmployeeScore ?? '—'}',
            isDark: isDark,
            scheme: scheme,
          ),
          ManagerKpiScoreSummaryRow(
            label: l10n.managerScore,
            value: '${score.totalManagerScore ?? '—'}',
            isDark: isDark,
            scheme: scheme,
          ),
          ManagerKpiScoreSummaryRow(
            label: l10n.date,
            value: range,
            isDark: isDark,
            scheme: scheme,
          ),
        ],
      ),
    );
  }
}
