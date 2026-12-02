import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/manager_navigation.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/assigned_task_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_section_title.dart';

/// Header with add-task button and the task cards of one salesman.
class TasksRepGroup extends StatelessWidget {
  const TasksRepGroup({
    super.key,
    required this.rep,
    required this.tasks,
    required this.onChanged,
  });

  final RepDayStats rep;
  final List<AssignedTask> tasks;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: ManagerSectionTitle(rep.label(l10n.isAr))),
              TextButton.icon(
                onPressed: () => _addTask(context),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.addTask),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final task in tasks)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AssignedTaskCard(
                task: task,
                onTap: () => _openRep(context, task.userId),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _addTask(BuildContext context) async {
    await openAssignTask(context, userId: rep.userId);
    onChanged();
  }

  Future<void> _openRep(BuildContext context, String userId) async {
    await openRepDetail(context, userId);
    onChanged();
  }
}
