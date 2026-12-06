import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/dashboard_stat_card.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_api_pulse_card.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_statuses_card.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_widget_count_bar.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_widget_section.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/dashboard/tasks_dashboard_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/dashboard/tasks_dashboard_state.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskApiDashboardBody extends StatelessWidget {
  const TaskApiDashboardBody({
    super.key,
    this.onOpenTask,
    this.workspaceName = 'GIROZ Workspace',
  });

  final Future<void> Function(BoardTask task)? onOpenTask;
  final String workspaceName;

  Future<void> _openItem(
    BuildContext context,
    TaskDashboardWidgetItem item,
  ) async {
    if (onOpenTask == null) return;
    await onOpenTask!(item.toBoardTask());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final wide = MediaQuery.sizeOf(context).width >= 700;

    return BlocBuilder<TasksDashboardCubit, TasksDashboardState>(
      builder: (context, state) {
        if (state.isLoading &&
            state.statuses.isEmpty &&
            state.recent.isEmpty &&
            state.opened.isEmpty &&
            state.overdue.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.hasError &&
            state.statuses.isEmpty &&
            state.recent.isEmpty &&
            state.opened.isEmpty &&
            state.overdue.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errorMessage ?? l10n.errorGeneric),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.read<TasksDashboardCubit>().load(),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            ),
          );
        }

        final total = state.statuses.fold<int>(
          0,
          (sum, item) => sum + item.tasksCount,
        );
        final done = state.statuses
            .where((status) => status.isEnd)
            .fold<int>(0, (sum, item) => sum + item.tasksCount);

        return AppPullRefresh(
          refreshing: state.isLoading,
          onRefresh: () => context.read<TasksDashboardCubit>().refresh(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
            children: [
              TaskDashboardApiPulseCard(
                totalTasks: total,
                doneTasks: done,
                workspaceName: workspaceName,
              ),
              const SizedBox(height: 16),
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
                    value: '$total',
                    icon: Icons.assignment_outlined,
                    color: AppColors.accentAmber,
                    iconColor: AppColors.secondary,
                    badge: l10n.allTasks,
                    badgeColor: const Color(0xFF767586),
                    isDark: isDark,
                  ),
                  DashboardStatCard(
                    title: l10n.openedTasks.toUpperCase(),
                    value: '${state.opened.length}',
                    icon: Icons.sync_rounded,
                    color: AppColors.secondaryBright,
                    iconColor: AppColors.secondaryBright,
                    badge: l10n.activeLabel,
                    badgeColor: AppColors.secondaryBright,
                    isDark: isDark,
                  ),
                  DashboardStatCard(
                    title: l10n.overdueTasks.toUpperCase(),
                    value: '${state.overdue.length}',
                    icon: Icons.flag_rounded,
                    color: AppColors.danger,
                    iconColor: AppColors.danger,
                    badge: l10n.priority,
                    badgeColor: AppColors.danger,
                    isDark: isDark,
                  ),
                  DashboardStatCard(
                    title: l10n.recentTasks.toUpperCase(),
                    value: '${state.recent.length}',
                    icon: Icons.history_rounded,
                    color: AppColors.secondary,
                    iconColor: AppColors.secondary,
                    badge: l10n.recentTasks,
                    badgeColor: AppColors.secondary,
                    isDark: isDark,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TaskDashboardStatusesCard(statuses: state.statusesSorted),
              const SizedBox(height: 16),
              TaskDashboardWidgetCountBar(
                count: state.widgetCount,
                canIncrease:
                    state.widgetCount < TasksDashboardCubit.maxWidgetCount,
                canDecrease:
                    state.widgetCount > TasksDashboardCubit.defaultWidgetCount,
                onIncrease: () =>
                    context.read<TasksDashboardCubit>().increaseWidgetCount(),
                onDecrease: () =>
                    context.read<TasksDashboardCubit>().decreaseWidgetCount(),
                onReset: () =>
                    context.read<TasksDashboardCubit>().resetWidgetCount(),
              ),
              const SizedBox(height: 12),
              TaskDashboardWidgetSection(
                title: l10n.recentTasks,
                items: state.recent,
                accent: AppColors.secondary,
                icon: Icons.history_rounded,
                onOpenItem: (item) => _openItem(context, item),
              ),
              const SizedBox(height: 16),
              TaskDashboardWidgetSection(
                title: l10n.openedTasks,
                items: state.opened,
                accent: AppColors.secondaryBright,
                icon: Icons.sync_rounded,
                onOpenItem: (item) => _openItem(context, item),
              ),
              const SizedBox(height: 16),
              TaskDashboardWidgetSection(
                title: l10n.overdueTasks,
                items: state.overdue,
                accent: AppColors.danger,
                icon: Icons.warning_amber_rounded,
                onOpenItem: (item) => _openItem(context, item),
              ),
            ],
          ),
        );
      },
    );
  }
}
