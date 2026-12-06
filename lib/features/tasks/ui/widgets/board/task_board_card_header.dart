import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';

class TaskBoardCardHeader extends StatelessWidget {
  const TaskBoardCardHeader({
    super.key,
    required this.task,
    required this.statusLabel,
    required this.statusColor,
    required this.statusFontColor,
  });

  final BoardTask task;
  final String statusLabel;
  final Color statusColor;
  final Color statusFontColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final project = task.projectTitle.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          task.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: scheme.onSurface,
          ),
        ),
        if (project.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            project,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            statusLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: statusFontColor,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ],
    );
  }
}
