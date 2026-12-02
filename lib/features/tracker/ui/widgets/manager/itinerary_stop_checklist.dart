import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/checklist_task_tile.dart';

/// Tasks of one itinerary stop with add and delete actions.
class ItineraryStopChecklist extends StatelessWidget {
  const ItineraryStopChecklist({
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
            Expanded(
              child: Text(
                '${l10n.taskChecklist} (${items.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.addChecklistTask),
            ),
          ],
        ),
        if (items.isEmpty)
          Text(
            l10n.optionalStopTasks,
            style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
          )
        else
          for (var index = 0; index < items.length; index++)
            ChecklistTaskTile(
              item: items[index],
              iconSize: 20,
              onDelete: () => onRemove(index),
            ),
      ],
    );
  }
}
