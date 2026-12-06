import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/screens/task_details_page.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_tab_empty_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_tab_section_header.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskSubtasksSection extends StatelessWidget {
  const TaskSubtasksSection({
    super.key,
    this.subtasks,
    this.onAddSubtask,
  });

  final List<TaskSubItem>? subtasks;
  final VoidCallback? onAddSubtask;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = subtasks;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TaskTabSectionHeader(
          title: l10n.subtasks,
          actionIcon: Icons.add_rounded,
          onAction: onAddSubtask,
        ),
        const SizedBox(height: 12),
        if (list == null || list.isEmpty)
          TaskTabEmptyState(
            icon: Icons.account_tree_outlined,
            message: l10n.noSubtasks,
          )
        else
          for (var i = 0; i < list.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Material(
              color: Colors.transparent,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                onTap: () => _openSubtask(context, list[i]),
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: TaskBoardCard.statusColor(
                    list[i].status,
                  ).withValues(alpha: 0.15),
                  child: Icon(
                    TaskBoardCard.statusIcon(list[i].status),
                    size: 16,
                    color: TaskBoardCard.statusColor(list[i].status),
                  ),
                ),
                title: Text(
                  list[i].title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: isDark ? Colors.white : AppColors.onSurface,
                  ),
                ),
                subtitle: list[i].description.trim().isEmpty &&
                        list[i].date.trim().isEmpty
                    ? null
                    : Text(
                        [
                          if (list[i].description.trim().isNotEmpty)
                            list[i].description.trim(),
                          if (list[i].date.trim().isNotEmpty)
                            list[i].date.trim(),
                        ].join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? Colors.white54
                              : AppColors.onSurfaceVariant,
                        ),
                      ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: isDark ? Colors.white38 : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
      ],
    );
  }

  void _openSubtask(BuildContext context, TaskSubItem subtask) {
    final id = subtask.id.trim();
    if (id.isEmpty || id == '0') return;
    Navigator.of(context).push<TaskDetailsResult>(
      MaterialPageRoute(
        builder: (_) => TaskDetailsPage(
          taskId: id,
          task: BoardTask(
            id: id,
            title: subtask.title,
            description: subtask.description,
            status: subtask.status,
            dueDate: subtask.date.isEmpty ? '—' : subtask.date,
            priority: subtask.priority,
          ),
        ),
      ),
    );
  }
}
