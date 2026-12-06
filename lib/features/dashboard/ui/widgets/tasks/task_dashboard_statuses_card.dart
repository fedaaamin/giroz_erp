import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/dashboard_breakdown_bar.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Status breakdown bars — same chrome as mock task breakdown card.
class TaskDashboardStatusesCard extends StatelessWidget {
  const TaskDashboardStatusesCard({super.key, required this.statuses});

  final List<TaskStatusSummary> statuses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = statuses.fold<int>(0, (sum, item) => sum + item.tasksCount);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.taskBreakdown,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              fontSize: 12,
              color: isDark ? Colors.white70 : AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (statuses.isEmpty)
            Text(
              l10n.noResults,
              style: TextStyle(color: scheme.onSurfaceVariant),
            )
          else
            for (final status in statuses) ...[
              DashboardBreakdownBar(
                label: '${status.name} (${status.tasksCount})',
                value: total == 0 ? 0 : status.tasksCount / total,
                color: parseTaskApiColor(
                  status.backGroundColor,
                  fallback: AppColors.secondary,
                ),
                isDark: isDark,
              ),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}
