import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/screens/task_details_page.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskSubtasksSection extends StatelessWidget {
  const TaskSubtasksSection({super.key, this.subtasks});

  final List<TaskSubItem>? subtasks;

  @override
  Widget build(BuildContext context) {
    final list = subtasks;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (list == null || list.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          AppLocalizations.of(context).noSubtasks,
          style: TextStyle(
            color: isDark ? Colors.white54 : AppColors.onSurfaceVariant,
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < list.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          ListTile(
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
                      if (list[i].date.trim().isNotEmpty) list[i].date.trim(),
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
