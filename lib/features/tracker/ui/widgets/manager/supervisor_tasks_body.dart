import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_tasks_state.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_empty_state.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/tasks_rep_group.dart';

/// Tasks grouped by salesman. Tasks of unknown owners are listed at the end.
class SupervisorTasksBody extends StatelessWidget {
  const SupervisorTasksBody({
    super.key,
    required this.state,
    required this.onChanged,
  });

  final TrackerTeamTasksState state;

  /// Called after a child screen closes, so the list can reload.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    if (state.tasks.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.45,
            child: ManagerEmptyState(
              icon: Icons.task_alt_outlined,
              title: l10n.noAssignedTasks,
              subtitle: l10n.addTask,
            ),
          ),
        ],
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        for (final rep in state.reps)
          if (state.tasksOf(rep.userId).isNotEmpty)
            TasksRepGroup(
              rep: rep,
              tasks: state.tasksOf(rep.userId),
              onChanged: onChanged,
            ),
        for (final task in state.unassignedOwnerTasks)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ManagerCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  task.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(task.userId),
              ),
            ),
          ),
      ],
    );
  }
}
