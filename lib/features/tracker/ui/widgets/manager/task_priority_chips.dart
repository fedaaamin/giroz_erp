import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/manager_display_helpers.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Choice chips for high / medium / low priority.
class TaskPriorityChips extends StatelessWidget {
  const TaskPriorityChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final TaskPriority selected;
  final ValueChanged<TaskPriority> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final priority in TaskPriority.values)
          ChoiceChip(
            avatar: Icon(
              taskPriorityIcon(priority),
              size: 16,
              color: taskPriorityColor(priority),
            ),
            label: Text(taskPriorityLabel(l10n, priority)),
            selected: selected == priority,
            onSelected: (_) => onSelected(priority),
          ),
      ],
    );
  }
}
