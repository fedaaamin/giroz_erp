import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dash_snapshot.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/pages/task_details_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskDashboardPriorityCard extends StatelessWidget {
  const TaskDashboardPriorityCard({
    super.key,
    required this.snapshot,
    this.onOpenTask,
  });

  final TaskDashSnapshot snapshot;
  final Future<void> Function(BoardTask task)? onOpenTask;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const primary = AppColors.secondary;
    final urgent = snapshot.urgent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.danger,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.priorityFocus,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  fontSize: 12,
                  color: isDark ? Colors.white70 : AppColors.onSurfaceVariant,
                ),
              ),
            ),
            const WidgetFavoriteButton(
              type: DashboardWidgetType.priorityMatrix,
              size: 18,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.urgentPriority,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  fontSize: 12,
                  color: isDark ? Colors.white70 : AppColors.onSurfaceVariant,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                l10n.actionNeeded(urgent.length),
                style: const TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (urgent.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                l10n.noUrgentTasks,
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.4),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          )
        else
          for (final task in urgent)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: isDark
                    ? scheme.surfaceContainerHigh
                    : scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                elevation: 0,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    if (onOpenTask != null) {
                      onOpenTask!(task);
                      return;
                    }
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TaskDetailsPage(
                          taskId: task.id,
                          task: task,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.06),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title.mock(context),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.duePrefix(formatBoardTaskDue(task)),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.white54
                                      : AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: primary.withValues(alpha: 0.7),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
