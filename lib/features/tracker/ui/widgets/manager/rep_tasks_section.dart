import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/assigned_task_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_section_title.dart';

/// Tasks assigned to one rep, with an add-task shortcut.
class RepTasksSection extends StatelessWidget {
  const RepTasksSection({
    super.key,
    required this.tasks,
    required this.onAddTask,
  });

  final List<AssignedTask> tasks;
  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: ManagerSectionTitle(l10n.assignedTasks)),
            TextButton.icon(
              onPressed: onAddTask,
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.addTask),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (tasks.isEmpty)
          ManagerCard(
            child: Text(
              l10n.noAssignedTasks,
              style: TextStyle(color: TrackerColors.textMuted),
            ),
          )
        else
          for (final task in tasks)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AssignedTaskCard(task: task),
            ),
      ],
    );
  }
}
