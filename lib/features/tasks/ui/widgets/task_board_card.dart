import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card_body.dart';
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
    this.onDragUpdate,
  });

  final BoardTask task;
  final bool compact;
  final VoidCallback? onTap;
  final VoidCallback? onSubtasks;
  final VoidCallback? onDragStarted;
  final VoidCallback? onDragEnded;
  final ValueChanged<Offset>? onDragUpdate;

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
    return LongPressDraggable<BoardTask>(
      data: localized,
      onDragStarted: onDragStarted,
      onDragUpdate: onDragUpdate == null
          ? null
          : (details) => onDragUpdate!(details.globalPosition),
      onDragEnd: (_) => onDragEnded?.call(),
      feedback: Material(
        color: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 8,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: MediaQuery.sizeOf(context).width * 0.75,
          child: TaskBoardCardBody(
            task: localized,
            compact: compact,
            ghost: true,
          ),
        ),
      ),
      childWhenDragging: TaskBoardCardBody(
        task: localized,
        compact: compact,
        ghost: true,
      ),
      child: TaskBoardCardBody(
        task: localized,
        compact: compact,
        onTap: onTap,
        onSubtasks: onSubtasks,
      ),
    );
  }
}
