import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';

class TaskBoardStatusPill extends StatelessWidget {
  const TaskBoardStatusPill({super.key, required this.status});

  final TaskBoardStatus status;

  @override
  Widget build(BuildContext context) {
    final color = TaskBoardCard.statusColor(status);
    final isTodo = status == TaskBoardStatus.todo;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isTodo
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.7)
            : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            TaskBoardCard.statusIcon(status),
            size: 14,
            color: isTodo ? scheme.onSurfaceVariant : color,
          ),
          const SizedBox(width: 4),
          Text(
            TaskBoardCard.statusLabel(status, context),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isTodo ? scheme.onSurfaceVariant : color,
            ),
          ),
        ],
      ),
    );
  }
}
