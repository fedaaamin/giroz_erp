import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/dashboard_stat_card.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dash_snapshot.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskDashboardStatsGridCard extends StatelessWidget {
  const TaskDashboardStatsGridCard({
    super.key,
    required this.snapshot,
    this.totalTasksColor = AppColors.secondary,
  });

  final TaskDashSnapshot snapshot;
  final Color totalTasksColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final wide = MediaQuery.sizeOf(context).width >= 700;
    const primary = AppColors.secondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: AlignmentDirectional.centerEnd,
          child: WidgetFavoriteButton(
            type: DashboardWidgetType.totalTasks,
            size: 18,
          ),
        ),
        const SizedBox(height: 4),
        GridView.count(
          crossAxisCount: wide ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: wide ? 1.45 : 1.28,
          children: [
            DashboardStatCard(
              title: l10n.totalTasks,
              value: '${snapshot.total}',
              icon: Icons.assignment_outlined,
              color: totalTasksColor,
              iconColor: primary,
              badge: '${snapshot.todo} ${l10n.statusTodo}',
              badgeColor: const Color(0xFF767586),
              isDark: isDark,
            ),
            DashboardStatCard(
              title: l10n.inProgress.toUpperCase(),
              value: '${snapshot.inProgress}',
              icon: Icons.sync_rounded,
              color: TaskBoardCard.statusColor(TaskBoardStatus.inProgress),
              iconColor: TaskBoardCard.statusColor(TaskBoardStatus.inProgress),
              badge: l10n.activeLabel,
              badgeColor: TaskBoardCard.statusColor(TaskBoardStatus.inProgress),
              isDark: isDark,
            ),
            DashboardStatCard(
              title: l10n.urgent.toUpperCase(),
              value: '${snapshot.urgent.length}',
              icon: Icons.flag_rounded,
              color: AppColors.danger,
              iconColor: AppColors.danger,
              badge: l10n.priority,
              badgeColor: AppColors.danger,
              isDark: isDark,
            ),
            DashboardStatCard(
              title: l10n.completed,
              value: '${snapshot.done}',
              icon: Icons.check_circle_outline_rounded,
              color: TaskBoardCard.statusColor(TaskBoardStatus.complete),
              iconColor: TaskBoardCard.statusColor(TaskBoardStatus.complete),
              badge: l10n.statusDone,
              badgeColor: TaskBoardCard.statusColor(TaskBoardStatus.complete),
              isDark: isDark,
            ),
          ],
        ),
      ],
    );
  }
}
