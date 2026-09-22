import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/dashboard_breakdown_bar.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dash_snapshot.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskDashboardBreakdownCard extends StatelessWidget {
  const TaskDashboardBreakdownCard({super.key, required this.snapshot});

  final TaskDashSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = snapshot.total;
    final rows = <(String, int, Color)>[
      (
        l10n.statusTodo,
        snapshot.todo,
        TaskBoardCard.statusColor(TaskBoardStatus.todo),
      ),
      (
        l10n.inProgress,
        snapshot.inProgress,
        TaskBoardCard.statusColor(TaskBoardStatus.inProgress),
      ),
      (
        l10n.pending,
        snapshot.pending,
        TaskBoardCard.statusColor(TaskBoardStatus.pending),
      ),
      (
        l10n.completed,
        snapshot.done,
        TaskBoardCard.statusColor(TaskBoardStatus.complete),
      ),
    ];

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
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.taskBreakdown,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    fontSize: 12,
                    color: isDark ? Colors.white70 : AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              const WidgetFavoriteButton(
                type: DashboardWidgetType.taskStatus,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final row in rows) ...[
            DashboardBreakdownBar(
              label: '${row.$1} (${row.$2})',
              value: total == 0 ? 0 : row.$2 / total,
              color: row.$3,
              isDark: isDark,
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}
