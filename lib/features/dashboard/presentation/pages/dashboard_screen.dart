import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dashboard_cards.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.tasks,
    this.onOpenTask,
    this.workspaceName = 'GIROZ Workspace',
  });

  final List<BoardTask> tasks;
  final Future<void> Function(BoardTask task)? onOpenTask;
  final String workspaceName;

  @override
  Widget build(BuildContext context) {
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
        TaskDashboardPriorityCard(
          snapshot: snapshot,
          onOpenTask: onOpenTask,
        ),
      ],
    );
  }
}
