import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/employee_kpi_list_metric.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/shared/kpi_status_chip.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class EmployeeKpiListCard extends StatelessWidget {
  const EmployeeKpiListCard({
    super.key,
    required this.item,
    required this.dateFmt,
    required this.scheme,
    required this.isDark,
    required this.l10n,
    required this.onTap,
  });

  final KpiScoreListItemModel item;
  final DateFormat dateFmt;
  final ColorScheme scheme;
  final bool isDark;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final range = _range(item.cycleStartDate, item.cycleEndDate);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? scheme.surfaceContainerHigh
                : AppColors.backgroundDeep,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      range,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: isDark ? scheme.onSurface : AppColors.secondary,
                      ),
                    ),
                  ),
                  KpiStatusChip(statusName: item.statusName ?? ''),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: EmployeeKpiListMetric(
                      label: l10n.total,
                      value: item.totalScore,
                      scheme: scheme,
                      emptyLabel: l10n.notAvailable,
                    ),
                  ),
                  Expanded(
                    child: EmployeeKpiListMetric(
                      label: l10n.employee,
                      value: item.employeeScore,
                      scheme: scheme,
                      emptyLabel: l10n.notAvailable,
                    ),
                  ),
                  Expanded(
                    child: EmployeeKpiListMetric(
                      label: l10n.manager,
                      value: item.managerScore,
                      scheme: scheme,
                      emptyLabel: l10n.notAvailable,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _range(DateTime? start, DateTime? end) {
    if (start == null && end == null) return l10n.notAvailable;
    if (start == null) return dateFmt.format(end!);
    if (end == null) return dateFmt.format(start);
    return '${dateFmt.format(start)} - ${dateFmt.format(end)}';
  }
}
