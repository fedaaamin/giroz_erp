import 'package:flutter/material.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card.dart';

class TaskBoardStatusPill extends StatelessWidget {
  const TaskBoardStatusPill({
    super.key,
    required this.status,
    this.statusName = '',
    this.statusBackGroundColor = '',
  });

  final TaskBoardStatus status;
  final String statusName;
  final String statusBackGroundColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = parseTaskApiColor(
      statusBackGroundColor,
      fallback: TaskBoardCard.statusColor(status),
    );
    final label = statusName.trim().isNotEmpty
        ? statusName.trim()
        : TaskBoardCard.statusLabel(status, context);
    final isNeutral = status == TaskBoardStatus.todo &&
        statusBackGroundColor.trim().isEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isNeutral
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
            color: isNeutral ? scheme.onSurfaceVariant : color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isNeutral ? scheme.onSurfaceVariant : color,
            ),
          ),
        ],
      ),
    );
  }
}
