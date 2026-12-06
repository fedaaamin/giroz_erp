import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';

class TasksKanbanStatusDropTarget extends StatelessWidget {
  const TasksKanbanStatusDropTarget({
    super.key,
    required this.label,
    required this.count,
    required this.accent,
    required this.labelColor,
    required this.selected,
    required this.dragging,
    required this.onSelect,
    required this.onAccept,
  });

  final String label;
  final int count;
  final Color accent;
  final Color labelColor;
  final bool selected;
  final bool dragging;
  final VoidCallback onSelect;
  final void Function(BoardTask task) onAccept;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return DragTarget<BoardTask>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) => onAccept(details.data),
      builder: (context, candidate, _) {
        final hovering = candidate.isNotEmpty;
        final validGlow = dragging;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: hovering
                ? accent.withValues(alpha: 0.42)
                : selected
                ? accent.withValues(alpha: 0.32)
                : accent.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: validGlow
                  ? (hovering
                        ? accent
                        : AppColors.secondary.withValues(alpha: 0.55))
                  : selected
                  ? accent
                  : accent.withValues(alpha: 0.35),
              width: validGlow || selected ? 2 : 1,
            ),
            boxShadow: validGlow
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.25),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: InkWell(
            onTap: onSelect,
            borderRadius: BorderRadius.circular(14),
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent,
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: labelColor == accent ? Colors.white : labelColor,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: selected ? labelColor : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
