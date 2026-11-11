import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_status_chip.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiEmployeeCard extends StatelessWidget {
  const ManagerKpiEmployeeCard({
    super.key,
    required this.employee,
    required this.isDark,
    required this.scheme,
    required this.onTap,
  });

  final ManagerKpiEmployee employee;
  final bool isDark;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = employee.name.trim();
    final cycleCount = employee.scores.length;
    final latest = employee.scoresNewestFirst;
    final latestStatus = latest.isEmpty ? '' : latest.first.statusName;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [scheme.surfaceContainerHigh, scheme.surface]
                : [Colors.white, const Color(0xFFF7FAFF)],
          ),
          color: isDark
              ? scheme.surfaceContainerHigh.withValues(alpha: 0.75)
              : Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? scheme.outline.withValues(alpha: 0.28)
                : Colors.white,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF004AC6).withValues(alpha: 0.07),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name.isEmpty ? l10n.notAvailable : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      height: 26 / 18,
                      letterSpacing: -0.3,
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                if (latestStatus.isNotEmpty)
                  ManagerKpiStatusChip(statusName: latestStatus),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.insights_rounded,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.kpiCycleCount(cycleCount),
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
