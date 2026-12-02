import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/manager_display_helpers.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Checklist item with kind icon and delete button.
class ChecklistTaskTile extends StatelessWidget {
  const ChecklistTaskTile({
    super.key,
    required this.item,
    required this.onDelete,
    this.iconSize = 24,
  });

  final TaskChecklistItem item;
  final VoidCallback onDelete;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Row(
      children: [
        Icon(
          taskKindIcon(item.kind),
          color: TrackerColors.primary,
          size: iconSize,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (item.detail.isNotEmpty)
                Text(
                  item.detail,
                  style: TextStyle(
                    fontSize: 12,
                    color: TrackerColors.textMuted,
                  ),
                ),
              Text(
                taskKindLabel(l10n, item.kind),
                style: TextStyle(fontSize: 11, color: TrackerColors.primary),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline, color: TrackerColors.danger),
        ),
      ],
    );
  }
}
