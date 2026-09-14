import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/management/status_strip.dart';

class StatusSidebar extends StatelessWidget {
  const StatusSidebar({
    super.key,
    required this.todo,
    required this.progress,
    required this.pending,
    required this.done,
    required this.onTap,
    required this.onAccept,
    this.draggingId,
  });

  final int todo;
  final int progress;
  final int pending;
  final int done;
  final String? draggingId;
  final ValueChanged<TaskBoardStatus> onTap;
  final void Function(String id, TaskBoardStatus status) onAccept;

  @override
  Widget build(BuildContext context) {
    final items = [
      (TaskBoardStatus.todo, 'TODO', todo),
      (TaskBoardStatus.inProgress, 'PROGRESS', progress),
      (TaskBoardStatus.pending, 'PENDING', pending),
      (TaskBoardStatus.complete, 'DONE', done),
    ];

    return Container(
      width: 56,
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerLowest
            .withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: StatusStrip(
                status: items[i].$1,
                label: items[i].$2,
                count: items[i].$3,
                showBorder: i < items.length - 1,
                onTap: () => onTap(items[i].$1),
                onAccept: (id) => onAccept(id, items[i].$1),
              ),
            ),
        ],
      ),
    );
  }
}
