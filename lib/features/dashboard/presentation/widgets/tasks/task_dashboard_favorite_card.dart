import 'package:flutter/material.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dash_snapshot.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dashboard_breakdown_card.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dashboard_priority_card.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dashboard_pulse_card.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dashboard_stats_grid_card.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';

export 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dash_snapshot.dart';
export 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dashboard_breakdown_card.dart';
export 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dashboard_priority_card.dart';
export 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dashboard_pulse_card.dart';
export 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dashboard_stats_grid_card.dart';

class TaskDashboardFavoriteCard extends StatelessWidget {
  const TaskDashboardFavoriteCard({
    super.key,
    required this.type,
    this.tasks,
    this.onOpenTask,
  });

  final DashboardWidgetType type;
  final List<BoardTask>? tasks;
  final Future<void> Function(BoardTask task)? onOpenTask;

  static final _demo = <BoardTask>[
    BoardTask(
      id: 'pt1',
      title: 'UI Implementation',
      description: 'Main screen interfaces.',
      status: TaskBoardStatus.inProgress,
      dueDate: '09-06-2026',
      dueAt: DateTime(2026, 6, 9),
      priority: 'Urgent',
    ),
    BoardTask(
      id: 'pt2',
      title: 'Task 2',
      description: 'Initial wireframes.',
      status: TaskBoardStatus.todo,
      dueDate: '08-06-2026',
      dueAt: DateTime(2026, 6, 8),
      priority: 'High',
    ),
    BoardTask(
      id: 'pt3',
      title: 'Task 3',
      description: 'User research interviews.',
      status: TaskBoardStatus.todo,
      dueDate: '09-06-2026',
    ),
    BoardTask(
      id: 'pt5',
      title: 'Task 5',
      description: 'Information architecture.',
      status: TaskBoardStatus.pending,
      dueDate: '09-06-2026',
    ),
    BoardTask(
      id: 'pt7',
      title: 'Task 7',
      description: 'Finishing UI components.',
      status: TaskBoardStatus.inProgress,
      dueDate: '10-06-2026',
      priority: 'Urgent',
    ),
    BoardTask(
      id: 'pt11',
      title: 'Task 11',
      description: 'Release notes.',
      status: TaskBoardStatus.complete,
      dueDate: '05-06-2026',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final snapshot = TaskDashSnapshot(tasks ?? _demo);

    return switch (type) {
      DashboardWidgetType.projectOverview => TaskDashboardPulseCard(
          snapshot: snapshot,
          workspaceName: 'GIROZ Workspace',
        ),
      DashboardWidgetType.totalTasks =>
        TaskDashboardStatsGridCard(snapshot: snapshot),
      DashboardWidgetType.taskStatus =>
        TaskDashboardBreakdownCard(snapshot: snapshot),
      DashboardWidgetType.priorityMatrix => TaskDashboardPriorityCard(
          snapshot: snapshot,
          onOpenTask: onOpenTask,
        ),
      _ => const SizedBox.shrink(),
    };
  }
}
