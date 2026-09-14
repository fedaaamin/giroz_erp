import 'package:flutter/material.dart';

class TaskDetailsBreadcrumb extends StatelessWidget {
  const TaskDetailsBreadcrumb({
    super.key,
    required this.parentLabel,
    required this.taskTitle,
  });

  final String parentLabel;
  final String taskTitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.05,
      color: scheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Text(parentLabel, style: style),
          Icon(
            Icons.chevron_right_rounded,
            size: 16,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
          Text(taskTitle, style: style),
        ],
      ),
    );
  }
}
