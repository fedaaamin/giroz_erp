import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/kpi_detail_score_metric.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_status_chip.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class EmployeeKpiSummaryHeader extends StatelessWidget {
  const EmployeeKpiSummaryHeader({
    super.key,
    required this.dateRange,
    required this.statusName,
    required this.managerName,
    required this.total,
    required this.employee,
    required this.manager,
    required this.l10n,
  });

  final String dateRange;
  final String statusName;
  final String managerName;
  final int? total;
  final int? employee;
  final int? manager;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: AppColors.secondary),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            dateRange,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? scheme.onSurface
                                  : AppColors.onSurface,
                            ),
                          ),
                        ),
                        ManagerKpiStatusChip(statusName: statusName),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.manager}: $managerName',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? scheme.surface.withValues(alpha: 0.4)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: KpiDetailScoreMetric(
                              label: l10n.total,
                              value: total,
                              accent: AppColors.onSurfaceVariant,
                              emptyLabel: l10n.notAvailable,
                              isDark: isDark,
                              scheme: scheme,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: scheme.outlineVariant.withValues(alpha: 0.5),
                          ),
                          Expanded(
                            child: KpiDetailScoreMetric(
                              label: l10n.employee,
                              value: employee,
                              accent: AppColors.accentGreen,
                              emptyLabel: l10n.notAvailable,
                              isDark: isDark,
                              scheme: scheme,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: scheme.outlineVariant.withValues(alpha: 0.5),
                          ),
                          Expanded(
                            child: KpiDetailScoreMetric(
                              label: l10n.manager,
                              value: manager,
                              accent: AppColors.secondary,
                              emptyLabel: l10n.notAvailable,
                              isDark: isDark,
                              scheme: scheme,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
