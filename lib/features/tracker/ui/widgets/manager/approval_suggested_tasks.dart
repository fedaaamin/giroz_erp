import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Visit tasks the salesman suggested for a new customer.
class ApprovalSuggestedTasks extends StatelessWidget {
  const ApprovalSuggestedTasks({super.key, required this.tasks});

  final List<TaskChecklistItem> tasks;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          l10n.customerVisitTasks,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
        ),
        const SizedBox(height: 4),
        for (final task in tasks)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              '• ${task.title}',
              style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
            ),
          ),
      ],
    );
  }
}
