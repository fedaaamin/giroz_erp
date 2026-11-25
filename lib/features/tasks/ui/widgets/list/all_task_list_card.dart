import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/screens/all_tasks_screen.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/list/all_task_quick_actions_menu.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/list/all_task_subtasks_count.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/list/mini_avatar.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final localized = task.localized(context);
    final statusColor = parseTaskApiColor(
      task.statusBackGroundColor,
      fallback: TaskBoardCard.statusColor(task.status),
    );
    final statusFontColor = parseTaskApiColor(
      task.statusFontColor,
      fallback: Colors.white,
    );
    final statusLabel = task.statusName.trim().isNotEmpty
        ? task.statusName.trim()
        : TaskBoardCard.statusLabel(task.status, context);
    final highPriority =
        task.priority == 'Urgent' || task.priority == 'High';
    final descriptionText = _plainDescription(localized.description);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: isDark ? const Color(0xFF171F2A) : const Color(0xFFFCFDFE),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.07)
                : statusColor.withValues(alpha: 0.22),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor.withValues(alpha: isDark ? 0.25 : 0.12),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusColor,
                    ),
                    child: Icon(
                      TaskBoardCard.statusIcon(task.status),
                      size: 18,
                      color: statusFontColor,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              localized.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                height: 1.3,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.onSurface,
                              ),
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
                      if (descriptionText.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          descriptionText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: isDark
                                ? Colors.white54
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(
                                alpha: isDark ? 0.22 : 0.12,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.06)
                                  : AppColors.backgroundDeep,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 13,
                                  color: isDark
                                      ? Colors.white54
                                      : AppColors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  localized.dueDate,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.white70
                                        : AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (highPriority)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: (task.priority == 'Urgent'
                                        ? AppColors.danger
                                        : AppColors.accentAmber)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                task.priority == 'Urgent'
                                    ? l10n.urgent
                                    : (task.priority ?? ''),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: task.priority == 'Urgent'
                                      ? AppColors.danger
                                      : AppColors.accentAmber,
                                ),
                              ),
                            ),
                          if (task.subtasksCount > 0)
                            AllTaskSubtasksCount(count: task.subtasksCount),
                          if (localized.assignees.isNotEmpty)
                            SizedBox(
                              width: localized.assignees.length > 1 ? 44 : 28,
                              height: 28,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  for (
                                    var i = 0;
                                    i < localized.assignees.take(2).length;
                                    i++
                                  )
                                    Positioned(
                                      left: i * 16.0,
                                      child: MiniAvatar(
                                        localized.assignees[i],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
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

String _plainDescription(String raw) {
  final withoutTags = raw.replaceAll(RegExp(r'<[^>]*>'), ' ');
  return withoutTags.replaceAll(RegExp(r'\s+'), ' ').trim();
}
