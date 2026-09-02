import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/domain/entities/task_assignees.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskBoardCard extends StatelessWidget {
  const TaskBoardCard({
    super.key,
    required this.task,
    this.compact = false,
    this.onTap,
    this.onSubtasks,
    this.onDragStarted,
    this.onDragEnded,
  });

  final BoardTask task;
  final bool compact;
  final VoidCallback? onTap;
  final VoidCallback? onSubtasks;
  final VoidCallback? onDragStarted;
  final VoidCallback? onDragEnded;

  static Color statusColor(TaskBoardStatus s) => switch (s) {
        TaskBoardStatus.todo => const Color(0xFF767586),
        TaskBoardStatus.inProgress => AppColors.secondary,
        TaskBoardStatus.pending => AppColors.accentAmber,
        TaskBoardStatus.complete => AppColors.accentGreen,
      };

  static String statusLabel(TaskBoardStatus s, [BuildContext? context]) {
    final l10n = context == null ? null : AppLocalizations.of(context);
    return switch (s) {
      TaskBoardStatus.todo => l10n?.statusTodo ?? 'To Do',
      TaskBoardStatus.inProgress => l10n?.inProgress ?? 'In Progress',
      TaskBoardStatus.pending => l10n?.pending ?? 'Pending',
      TaskBoardStatus.complete => l10n?.statusDone ?? 'Done',
    };
  }

  static IconData statusIcon(TaskBoardStatus s) => switch (s) {
        TaskBoardStatus.todo => Icons.radio_button_checked,
        TaskBoardStatus.inProgress => Icons.sync_rounded,
        TaskBoardStatus.pending => Icons.pause_circle_outline_rounded,
        TaskBoardStatus.complete => Icons.check_circle_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final localized = task.localized(context);
    return LongPressDraggable<String>(
      data: task.id,
      onDragStarted: onDragStarted,
      onDragEnd: (_) => onDragEnded?.call(),
      feedback: Material(
        color: Colors.transparent,
        elevation: 8,
        borderRadius: BorderRadius.circular(12),
        child: Opacity(
          opacity: 0.35,
          child: SizedBox(
            width: 240,
            child: _TaskBoardCardBody(
              task: localized,
              compact: compact,
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.35,
        child: _TaskBoardCardBody(
          task: localized,
          compact: compact,
          ghost: true,
        ),
      ),
      child: _TaskBoardCardBody(
        task: localized,
        compact: compact,
        onTap: onTap,
        onSubtasks: onSubtasks,
      ),
    );
  }
}

class _TaskBoardCardBody extends StatelessWidget {
  const _TaskBoardCardBody({
    required this.task,
    required this.compact,
    this.onTap,
    this.onSubtasks,
    this.ghost = false,
  });

  final BoardTask task;
  final bool compact;
  final VoidCallback? onTap;
  final VoidCallback? onSubtasks;
  final bool ghost;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = TaskBoardCard.statusColor(task.status);
    final count = task.subtasks.isNotEmpty
        ? task.subtasks.length
        : task.subtasksCount;
    final cardColor = isDark
        ? scheme.surfaceContainerHigh
        : const Color(0xFFEFF4FF);

    return Material(
      color: ghost ? cardColor.withValues(alpha: 0.35) : cardColor,
      elevation: ghost ? 0 : 1,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: ghost ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(color: color, width: 4),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: compact ? 8 : 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color:
                              isDark ? scheme.onSurface : AppColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusPill(status: task.status),
                  ],
                ),
                if (!compact) ...[
                  const SizedBox(height: 8),
                  Text(
                    task.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      for (final a in task.assignees)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _InitialAvatar(name: a),
                            const SizedBox(width: 4),
                            Text(
                              a,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        task.dueDate,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  if (task.priority == 'Urgent') ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.flag_rounded,
                            size: 16, color: AppColors.danger),
                        const SizedBox(width: 6),
                        Text(
                          AppLocalizations.of(context).urgent,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (task.progress != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: task.progress! / 100,
                              minHeight: 4,
                              backgroundColor: scheme.surfaceContainerHighest,
                              color: isDark ? scheme.onSurface : Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${task.progress}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
                const SizedBox(height: 8),
                Material(
                  color: Colors.black.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: ghost ? null : onSubtasks,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.checklist_rounded, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            AppLocalizations.of(context).subtasksLabel(count),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final TaskBoardStatus status;

  @override
  Widget build(BuildContext context) {
    final color = TaskBoardCard.statusColor(status);
    final isTodo = status == TaskBoardStatus.todo;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isTodo
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.7)
            : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            TaskBoardCard.statusIcon(status),
            size: 14,
            color: isTodo ? scheme.onSurfaceVariant : color,
          ),
          const SizedBox(width: 4),
          Text(
            TaskBoardCard.statusLabel(status, context),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isTodo ? scheme.onSurfaceVariant : color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initials = TaskAssignees.initials(name);
    final isFirst = name == TaskAssignees.defaults.first;
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFirst ? const Color(0xFFD8E2FF) : const Color(0xFFDAE2FD),
      ),
      child: Text(
        initials,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: isFirst ? const Color(0xFF001A42) : const Color(0xFF131B2E),
        ),
      ),
    );
  }
}
