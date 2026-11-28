import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/list/all_task_assignee_stack.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/list/all_task_date_range.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/list/all_task_meta_chip.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card_header.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card_subtasks_button.dart';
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

  String _plainDescription(String raw) {
    final withoutTags = raw.replaceAll(RegExp(r'<[^>]*>'), ' ');
    return withoutTags.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final statusColor = parseTaskApiColor(
      task.statusBackGroundColor,
      fallback: TaskBoardCard.statusColor(task.status),
    );
    final statusFontColor = parseTaskApiColor(
      task.statusFontColor,
      fallback: statusColor,
    );
    final statusLabel = task.statusName.trim().isNotEmpty
        ? task.statusName.trim()
        : TaskBoardCard.statusLabel(task.status, context);
    final priority = task.priority?.trim() ?? '';
    final highPriority = priority == 'Urgent' || priority == 'High';
    final priorityColor = priority == 'Urgent'
        ? AppColors.danger
        : (priority == 'High' ? AppColors.accentAmber : AppColors.secondary);
    final descriptionText = _plainDescription(task.description);
    final subtaskCount = task.subtasks.isNotEmpty
        ? task.subtasks.length
        : task.subtasksCount;
    final fillColor = isDark ? scheme.surfaceContainerLow : Colors.white;
    final borderColor = scheme.outlineVariant.withValues(alpha: 0.45);

    return Opacity(
      opacity: ghost ? 0.35 : 1,
      child: Material(
        color: fillColor,
        elevation: 0,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: ghost ? null : onTap,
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
                  padding: EdgeInsets.fromLTRB(
                    16,
                    compact ? 10 : 14,
                    14,
                    compact ? 10 : 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TaskBoardCardHeader(
                        task: task,
                        statusLabel: statusLabel,
                        statusColor: statusColor,
                        statusFontColor: statusFontColor,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (task.assignees.isNotEmpty)
                            AllTaskAssigneeStack(assignees: task.assignees)
                          else
                            Text(
                              '—',
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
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
                      if (!compact && descriptionText.isNotEmpty) ...[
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
                      if (!compact) ...[
                        const SizedBox(height: 10),
                        AllTaskDateRange(
                          startDate: task.startDate,
                          dueDate: task.dueDate,
                        ),
                      ],
                      const SizedBox(height: 10),
                      TaskBoardCardSubtasksButton(
                        count: subtaskCount,
                        enabled: !ghost,
                        onTap: onSubtasks,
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
