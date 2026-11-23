import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_initial_avatar.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_status_pill.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskBoardCardBody extends StatelessWidget {
  const TaskBoardCardBody({
    super.key,
    required this.task,
    required this.compact,
    this.onTap,
    this.onSubtasks,
    this.ghost = false,
  });

  final BoardTask task;
  final bool compact;
  final VoidCallback? onTap;
  final VoidCallback? onSubtasks;
  final bool ghost;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = TaskBoardCard.statusColor(task.status);
    final count = task.subtasks.isNotEmpty
        ? task.subtasks.length
        : task.subtasksCount;
    final cardColor = isDark
        ? scheme.surfaceContainerHigh
        : const Color(0xFFEFF4FF);

    return Material(
      color: ghost ? cardColor.withValues(alpha: 0.35) : cardColor,
      elevation: ghost ? 0 : 1,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: ghost ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border(left: BorderSide(color: color, width: 4)),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: compact ? 8 : 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? scheme.onSurface
                              : AppColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TaskBoardStatusPill(status: task.status),
                  ],
                ),
                if (!compact) ...[
                  const SizedBox(height: 8),
                  Text(
                    task.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      for (final a in task.assignees)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TaskBoardInitialAvatar(name: a),
                            const SizedBox(width: 4),
                            Text(
                              a,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        task.dueDate,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  if (task.priority == 'Urgent') ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.flag_rounded,
                          size: 16,
                          color: AppColors.danger,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          AppLocalizations.of(context).urgent,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (task.progress != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: task.progress! / 100,
                              minHeight: 4,
                              backgroundColor: scheme.surfaceContainerHighest,
                              color: isDark ? scheme.onSurface : Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${task.progress}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
                const SizedBox(height: 8),
                Material(
                  color: Colors.black.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: ghost ? null : onSubtasks,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.checklist_rounded, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            AppLocalizations.of(context).subtasksLabel(count),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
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
