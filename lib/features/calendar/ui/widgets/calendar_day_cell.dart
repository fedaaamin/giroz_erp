import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card.dart';

class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell({
    super.key,
    required this.day,
    required this.selected,
    required this.isDark,
    required this.scheme,
    required this.tasks,
    required this.primary,
    required this.onTap,
  });

  final int day;
  final bool selected;
  final bool isDark;
  final ColorScheme scheme;
  final List<BoardTask> tasks;
  final Color primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final overflow = tasks.length > 3 ? tasks.length - 3 : 0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.fromLTRB(2, 4, 2, 2),
        decoration: BoxDecoration(
          color: selected
              ? primary.withValues(alpha: 0.08)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : scheme.surfaceContainerLow),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? primary : Colors.black.withValues(alpha: 0.08),
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          children: [
            Flexible(
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? primary : Colors.transparent,
                  ),
                  child: Text(
                    '$day',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      color: selected
                          ? Colors.white
                          : (isDark ? Colors.white70 : AppColors.onSurface),
                    ),
                  ),
                ),
              ),
            ),
            if (tasks.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 1),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final t in tasks.take(3))
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: parseTaskApiColor(
                              t.statusBackGroundColor,
                              fallback: TaskBoardCard.statusColor(t.status),
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                      if (overflow > 0) ...[
                        const SizedBox(width: 2),
                        Text(
                          '+$overflow',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            color: selected
                                ? primary
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
