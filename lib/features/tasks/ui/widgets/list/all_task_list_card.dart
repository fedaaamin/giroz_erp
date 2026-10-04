import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/screens/all_tasks_screen.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/list/mini_avatar.dart';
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
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final urgent =
        this.task.priority == 'Urgent' || this.task.priority == 'High';
    final task = this.task.localized(context);

    return Material(
      color: isDark
          ? scheme.surfaceContainerHigh
          : scheme.surfaceContainerLowest,
      elevation: isDark ? 0 : 1,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          task.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.3,
                            color: isDark
                                ? Colors.white60
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 14,
                              color: isDark
                                  ? Colors.white54
                                  : AppColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              task.dueDate,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.white54
                                    : AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (urgent)
                    Container(
                      margin: const EdgeInsets.only(right: 4, top: 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE4E6),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        l10n.urgent,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF9F1239),
                        ),
                      ),
                    ),
                  PopupMenuButton<TaskQuickAction>(
                    tooltip: l10n.quickActionsTooltip,
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.more_vert,
                      color: isDark
                          ? Colors.white70
                          : AppColors.onSurfaceVariant,
                    ),
                    onSelected: onQuickAction,
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: TaskQuickAction.edit,
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.edit_outlined),
                          title: Text(l10n.editTask),
                        ),
                      ),
                      PopupMenuItem(
                        value: TaskQuickAction.changeStatus,
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.swap_horiz_rounded),
                          title: Text(l10n.changeStatus),
                        ),
                      ),
                      PopupMenuItem(
                        value: TaskQuickAction.assignUsers,
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.person_add_alt_1_outlined),
                          title: Text(l10n.assignUsers),
                        ),
                      ),
                      PopupMenuItem(
                        value: TaskQuickAction.delete,
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.delete_outline,
                            color: AppColors.danger,
                          ),
                          title: Text(
                            l10n.deleteTask,
                            style: const TextStyle(color: AppColors.danger),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (task.assignees.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    SizedBox(
                      width: task.assignees.length > 1 ? 44 : 28,
                      height: 28,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (
                            var i = 0;
                            i < task.assignees.take(2).length;
                            i++
                          )
                            Positioned(
                              left: i * 16.0,
                              child: MiniAvatar(task.assignees[i]),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        task.assignees.join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
