import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';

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

  static String statusLabel(TaskBoardStatus s) => switch (s) {
        TaskBoardStatus.todo => 'To Do',
        TaskBoardStatus.inProgress => 'In Progress',
        TaskBoardStatus.pending => 'Pending',
        TaskBoardStatus.complete => 'Done',
      };

  static IconData statusIcon(TaskBoardStatus s) => switch (s) {
        TaskBoardStatus.todo => Icons.radio_button_checked,
        TaskBoardStatus.inProgress => Icons.sync_rounded,
        TaskBoardStatus.pending => Icons.pause_circle_outline_rounded,
        TaskBoardStatus.complete => Icons.check_circle_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = statusColor(task.status);
    final count = task.subtasks.isNotEmpty
        ? task.subtasks.length
        : task.subtasksCount;

    final card = Material(
      color: isDark
          ? scheme.surfaceContainerHigh
          : const Color(0xFFEFF4FF),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: compact ? 8 : 16,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(color: color, width: 4),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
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
                Row(
                  children: [
                    for (final a in task.assignees) ...[
                      _InitialAvatar(letter: a),
                      const SizedBox(width: 4),
                    ],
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
                  const Row(
                    children: [
                      Icon(Icons.flag_rounded, size: 16, color: AppColors.danger),
                      SizedBox(width: 6),
                      Text(
                        'Urgent',
                        style: TextStyle(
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
                  onTap: onSubtasks,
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
                          'Sub-tasks: $count',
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
    );

    return LongPressDraggable<String>(
      data: task.id,
      onDragStarted: onDragStarted,
      onDragEnd: (_) => onDragEnded?.call(),
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 240,
          child: Opacity(opacity: 0.9, child: card),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: card),
      child: card,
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
            TaskBoardCard.statusLabel(status),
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
  const _InitialAvatar({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    final isA = letter.toUpperCase() == 'A';
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isA ? const Color(0xFFD8E2FF) : const Color(0xFFDAE2FD),
      ),
      child: Text(
        letter.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: isA ? const Color(0xFF001A42) : const Color(0xFF131B2E),
        ),
      ),
    );
  }
}
