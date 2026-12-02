import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/manager_display_helpers.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Task title and the dot-separated detail line under it.
class AssignedTaskTexts extends StatelessWidget {
  const AssignedTaskTexts({super.key, required this.task});

  final AssignedTask task;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            decoration: task.done ? TextDecoration.lineThrough : null,
          ),
        ),
        Text(
          _detailLine(l10n),
          style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
        ),
      ],
    );
  }

  String _detailLine(TrackerL10n l10n) {
    return [
      if (task.fromItinerary) l10n.journey,
      taskPriorityLabel(l10n, task.priority),
      if (task.dueAt != null) AppFormat.dateTime(task.dueAt!),
      if (task.checklist.isNotEmpty)
        '${task.checklist.length} ${l10n.taskChecklist}',
      if (task.areaName != null) task.areaName!,
      if (task.customerName != null) task.customerName!,
    ].join(' · ');
  }
}
