import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_details_meta_tile.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskStatusPriorityRow extends StatelessWidget {
  const TaskStatusPriorityRow({
    super.key,
    required this.status,
    required this.priority,
    required this.onStatusChanged,
    required this.onPriorityChanged,
    this.task,
  });

  final String status;
  final String? priority;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<String?> onPriorityChanged;
  final BoardTask? task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusLabel = status.trim().isNotEmpty
        ? status.trim()
        : (task?.statusName.trim().isNotEmpty == true
              ? task!.statusName.trim()
              : l10n.taskStatus);
    final statusColor = parseTaskApiColor(
      task?.statusBackGroundColor ?? '',
      fallback: task == null
          ? AppColors.secondary
          : TaskBoardCard.statusColor(task!.status),
    );
    final priorityLabel = (priority ?? task?.priority ?? '').trim();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TaskDetailsMetaTile(
            icon: Icons.flag_outlined,
            label: l10n.taskStatus,
            value: statusLabel,
            accent: statusColor,
            valueColor: statusColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TaskDetailsMetaTile(
            icon: Icons.low_priority_rounded,
            label: l10n.taskPriority,
            value: priorityLabel.isEmpty ? '—' : priorityLabel,
            accent: AppColors.accentAmber,
          ),
        ),
      ],
    );
  }
}
