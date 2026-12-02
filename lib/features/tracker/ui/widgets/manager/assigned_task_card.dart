import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/assigned_task_texts.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_status_chip.dart';

/// Task assigned to a salesman with done / pending chip.
class AssignedTaskCard extends StatelessWidget {
  const AssignedTaskCard({super.key, required this.task, this.onTap});

  final AssignedTask task;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return ManagerCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            task.done ? Icons.check_circle : Icons.radio_button_unchecked,
            color: task.done ? TrackerColors.success : TrackerColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(child: AssignedTaskTexts(task: task)),
          ManagerStatusChip(
            label: task.done ? l10n.done : l10n.pending,
            tone: task.done ? ManagerChipTone.success : ManagerChipTone.warning,
          ),
        ],
      ),
    );
  }
}
