import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';

/// Soft status metric: muted fill + gentle accent.
class TaskDashboardStatusChip extends StatelessWidget {
  const TaskDashboardStatusChip({super.key, required this.status});

  final TaskStatusSummary status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = parseTaskApiColor(
      status.backGroundColor,
      fallback: AppColors.secondary,
    );

    return Container(
      width: 108,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: accent.withValues(alpha: isDark ? 0.18 : 0.08),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${status.tasksCount}',
            style: TextStyle(
              fontSize: 20,
              height: 1.1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: isDark ? scheme.onSurface : AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            status.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              height: 1.25,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
