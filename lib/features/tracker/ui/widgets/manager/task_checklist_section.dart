import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/checklist_task_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_section_title.dart';

/// Checklist of a new task with add and delete actions.
class TaskChecklistSection extends StatelessWidget {
  const TaskChecklistSection({
    super.key,
    required this.items,
    required this.onAdd,
    required this.onRemove,
  });

  final List<TaskChecklistItem> items;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: ManagerSectionTitle(l10n.taskChecklist)),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.addChecklistTask),
            ),
          ],
        ),
        if (items.isEmpty)
          ManagerCard(
            child: Text(
              l10n.addTaskItem,
              style: TextStyle(color: TrackerColors.textMuted),
            ),
          )
        else
          for (var index = 0; index < items.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ManagerCard(
                child: ChecklistTaskTile(
                  item: items[index],
                  onDelete: () => onRemove(index),
                ),
              ),
            ),
      ],
    );
  }
}
