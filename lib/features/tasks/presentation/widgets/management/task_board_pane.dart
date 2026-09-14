import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/management/status_sidebar.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';

class TaskBoardPane extends StatelessWidget {
  const TaskBoardPane({
    super.key,
    required this.tasks,
    required this.todoCount,
    required this.progressCount,
    required this.pendingCount,
    required this.doneCount,
    required this.draggingId,
    required this.onOpenDetails,
    required this.onOpenSubtasks,
    required this.onDragStarted,
    required this.onDragEnded,
    required this.onStatusTap,
    required this.onStatusAccept,
  });

  final List<BoardTask> tasks;
  final int todoCount;
  final int progressCount;
  final int pendingCount;
  final int doneCount;
  final String? draggingId;
  final ValueChanged<BoardTask> onOpenDetails;
  final ValueChanged<BoardTask> onOpenSubtasks;
  final ValueChanged<BoardTask> onDragStarted;
  final VoidCallback onDragEnded;
  final ValueChanged<TaskBoardStatus> onStatusTap;
  final void Function(String id, TaskBoardStatus status) onStatusAccept;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.25),
                ),
              ),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: tasks.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final t = tasks[i];
                  return TaskBoardCard(
                    task: t,
                    compact: false,
                    onTap: () => onOpenDetails(t),
                    onSubtasks: () => onOpenSubtasks(t),
                    onDragStarted: () => onDragStarted(t),
                    onDragEnded: onDragEnded,
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          StatusSidebar(
            todo: todoCount,
            progress: progressCount,
            pending: pendingCount,
            done: doneCount,
            draggingId: draggingId,
            onTap: onStatusTap,
            onAccept: onStatusAccept,
          ),
        ],
      ),
    );
  }
}
