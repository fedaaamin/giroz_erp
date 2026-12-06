import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/screens/task_details_page.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/board_subtask_tile.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class BoardSubtasksDialog extends StatelessWidget {
  const BoardSubtasksDialog({super.key, required this.task});

  final BoardTask task;

  static Future<void> show(BuildContext context, BoardTask task) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BoardSubtasksDialog(task: task),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final list = task.subtasks;
    final count = list.isNotEmpty ? list.length : task.subtasksCount;

    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      builder: (_, controller) {
        return Material(
          color: scheme.surfaceContainerLowest,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.subtasks,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            task.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.account_tree_outlined,
                                size: 40,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.noSubtasks,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: controller,
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, index) {
                          final subtask = list[index];
                          return BoardSubtaskTile(
                            subtask: subtask,
                            onTap: () => _openSubtaskDetails(context, subtask),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openSubtaskDetails(BuildContext context, TaskSubItem subtask) {
    final id = subtask.id.trim();
    if (id.isEmpty || id == '0') return;
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push<TaskDetailsResult>(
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
