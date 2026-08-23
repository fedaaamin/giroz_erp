import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/pages/task_details_page.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.tasks,
    this.onOpenTask,
    this.workspaceName = 'Lumina Workspace',
  });

  final List<BoardTask> tasks;
  final Future<void> Function(BoardTask task)? onOpenTask;
  final String workspaceName;

  static const _primary = AppColors.secondary;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 700;

    final total = tasks.length;
    final todo = tasks.where((t) => t.status == TaskBoardStatus.todo).length;
    final inProgress =
        tasks.where((t) => t.status == TaskBoardStatus.inProgress).length;
    final pending =
        tasks.where((t) => t.status == TaskBoardStatus.pending).length;
    final done =
        tasks.where((t) => t.status == TaskBoardStatus.complete).length;
    final urgent = tasks
        .where(
          (t) =>
              t.priority == 'Urgent' ||
              t.priority == 'High',
        )
        .toList();
    final progress = total == 0 ? 0.0 : done / total;

    final breakdown = <(String, int, Color)>[
      (l10n.statusTodo, todo, TaskBoardCard.statusColor(TaskBoardStatus.todo)),
      (
        l10n.inProgress,
        inProgress,
        TaskBoardCard.statusColor(TaskBoardStatus.inProgress),
      ),
      (l10n.pending, pending, TaskBoardCard.statusColor(TaskBoardStatus.pending)),
      (
        l10n.completed,
        done,
        TaskBoardCard.statusColor(TaskBoardStatus.complete),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _primary,
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.secondary, AppColors.secondaryBright],
            ),
            boxShadow: [
              BoxShadow(
                color: _primary.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
              child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.projectPulse,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      workspaceName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.tasksCompletedOf(done, total),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const WidgetFavoriteButton(
                type: DashboardWidgetType.projectOverview,
                size: 22,
                inactiveColor: Colors.white,
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 72,
                height: 72,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      strokeWidth: 6,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      color: Colors.white,
                    ),
                    Center(
                      child: Text(
                        '${(progress * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
            _StatCard(
              title: l10n.totalTasks,
              value: '$total',
              icon: Icons.assignment_outlined,
              color: AppColors.onSurface,
              iconColor: _primary,
              badge: '$todo ${l10n.statusTodo}',
              badgeColor: const Color(0xFF767586),
              isDark: isDark,
            ),
            _StatCard(
              title: l10n.inProgress.toUpperCase(),
              value: '$inProgress',
              icon: Icons.sync_rounded,
              color: TaskBoardCard.statusColor(TaskBoardStatus.inProgress),
              iconColor: TaskBoardCard.statusColor(TaskBoardStatus.inProgress),
              badge: l10n.activeLabel,
              badgeColor: TaskBoardCard.statusColor(TaskBoardStatus.inProgress),
              isDark: isDark,
            ),
            _StatCard(
              title: l10n.urgent.toUpperCase(),
              value: '${urgent.length}',
              icon: Icons.flag_rounded,
              color: AppColors.danger,
              iconColor: AppColors.danger,
              badge: l10n.priority,
              badgeColor: AppColors.danger,
              isDark: isDark,
            ),
            _StatCard(
              title: l10n.completed,
              value: '$done',
              icon: Icons.check_circle_outline_rounded,
              color: TaskBoardCard.statusColor(TaskBoardStatus.complete),
              iconColor: TaskBoardCard.statusColor(TaskBoardStatus.complete),
              badge: l10n.statusDone,
              badgeColor: TaskBoardCard.statusColor(TaskBoardStatus.complete),
              isDark: isDark,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? scheme.surfaceContainerHigh
                : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.taskBreakdown,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        fontSize: 12,
                        color: isDark
                            ? Colors.white70
                            : AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const WidgetFavoriteButton(
                    type: DashboardWidgetType.taskStatus,
                    size: 18,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final row in breakdown) ...[
                _BreakdownBar(
                  label: '${row.$1} (${row.$2})',
                  value: total == 0 ? 0 : row.$2 / total,
                  color: row.$3,
                  isDark: isDark,
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.danger,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.priorityFocus,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  fontSize: 12,
                  color: isDark ? Colors.white70 : AppColors.onSurfaceVariant,
                ),
              ),
            ),
            const WidgetFavoriteButton(
              type: DashboardWidgetType.priorityMatrix,
              size: 18,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.urgentPriority,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  fontSize: 12,
                  color: isDark ? Colors.white70 : AppColors.onSurfaceVariant,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                l10n.actionNeeded(urgent.length),
                style: const TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (urgent.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                l10n.noUrgentTasks,
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.4),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          )
        else
          for (final task in urgent)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: isDark
                ? scheme.surfaceContainerHigh
                : scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                elevation: 0,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    if (onOpenTask != null) {
                      onOpenTask!(task);
                      return;
                    }
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TaskDetailsPage(
                          taskId: task.id,
                          task: task,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.06),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.duePrefix(_formatDue(task)),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.white54
                                      : AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: _primary.withValues(alpha: 0.7),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }

  static String _formatDue(BoardTask task) {
    final d = task.dueAt ?? BoardTask.parseDueDate(task.dueDate);
    if (d == null) return task.dueDate;
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '$mm/$dd/${d.year} 12:00 AM';
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.badge,
    required this.badgeColor,
    required this.isDark,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final String badge;
  final Color badgeColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: isDark
                        ? Colors.white54
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              Icon(icon, color: iconColor, size: 20),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1.1,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  color: badgeColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownBar extends StatelessWidget {
  const _BreakdownBar({
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  final String label;
  final double value;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : AppColors.onSurface,
                ),
              ),
            ),
            Text(
              '${(value * 100).round()}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor:
                isDark ? Colors.white12 : const Color(0xFFE5E7EB),
            color: color,
          ),
        ),
      ],
    );
  }
}
