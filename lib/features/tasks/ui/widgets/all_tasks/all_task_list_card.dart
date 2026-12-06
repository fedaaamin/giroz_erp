import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/screens/all_tasks_screen.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/all_task_assignee_stack.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/all_task_comments_count.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/all_task_date_range.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/all_task_meta_chip.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/all_task_quick_actions_menu.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/board_subtasks_dialog.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card_subtasks_button.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/common/task_card_style.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AllTaskListCard extends StatelessWidget {
  const AllTaskListCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onQuickAction,
  });

  final BoardTask task;
  final VoidCallback onTap;
  final ValueChanged<TaskQuickAction> onQuickAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final statusStyle = TaskCardStatusStyle.fromTask(task, context);
    final statusColor = statusStyle.background;
    final statusFontColor = statusStyle.foreground;
    final statusLabel = statusStyle.label;
    final priority = task.priority?.trim() ?? '';
    final highPriority = isHighTaskPriority(priority);
    final priorityColor = taskPriorityAccent(priority);
    final descriptionText = stripTaskHtml(task.description);
    final project = task.projectTitle.trim();
    final subtaskCount = task.subtasks.isNotEmpty
        ? task.subtasks.length
        : task.subtasksCount;
    final fillColor = isDark ? scheme.surfaceContainerLow : Colors.white;
    final borderColor = scheme.outlineVariant.withValues(alpha: 0.45);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: fillColor,
        elevation: 0,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 4, color: statusColor),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                if (project.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    project,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    statusLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: statusFontColor,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AllTaskQuickActionsMenu(
                            onQuickAction: onQuickAction,
                            iconColor: isDark
                                ? Colors.white54
                                : AppColors.onSurfaceVariant,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (task.assignees.isNotEmpty)
                            AllTaskAssigneeStack(
                              assignees: task.assignees,
                            )
                          else
                            Text(
                              '—',
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          if (task.commentsCount > 0) ...[
                            const SizedBox(width: 10),
                            AllTaskCommentsCount(count: task.commentsCount),
                          ],
                          const Spacer(),
                          if (priority.isNotEmpty)
                            AllTaskMetaChip(
                              label: priority == 'Urgent'
                                  ? l10n.urgent
                                  : priority,
                              color: highPriority
                                  ? priorityColor
                                  : AppColors.secondary,
                            ),
                        ],
                      ),
                      if (descriptionText.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          descriptionText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      AllTaskDateRange(
                        startDate: task.startDate,
                        dueDate: task.dueDate,
                      ),
                      const SizedBox(height: 10),
                      TaskBoardCardSubtasksButton(
                        count: subtaskCount,
                        enabled: true,
                        onTap: () => BoardSubtasksDialog.show(context, task),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
