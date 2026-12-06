import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_api_dashboard_body.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_cards.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.tasks,
    this.onOpenTask,
    this.workspaceName = 'GIROZ Workspace',
    this.useApiWidgets = false,
  });

  final List<BoardTask> tasks;
  final Future<void> Function(BoardTask task)? onOpenTask;
  final String workspaceName;
  final bool useApiWidgets;

  @override
  Widget build(BuildContext context) {
    if (useApiWidgets) {
      return TaskApiDashboardBody(onOpenTask: onOpenTask);
    }

    final snapshot = TaskDashSnapshot(tasks);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        TaskDashboardPulseCard(
          snapshot: snapshot,
          workspaceName: workspaceName,
        ),
        const SizedBox(height: 16),
        TaskDashboardStatsGridCard(
          snapshot: snapshot,
          totalTasksColor: AppColors.accentAmber,
        ),
        const SizedBox(height: 16),
        TaskDashboardBreakdownCard(snapshot: snapshot),
        const SizedBox(height: 16),
        TaskDashboardPriorityCard(snapshot: snapshot, onOpenTask: onOpenTask),
      ],
    );
  }
}
