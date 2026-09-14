import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/pages/task_details_page.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class CalendarDayAgenda extends StatelessWidget {
  const CalendarDayAgenda({
    super.key,
    required this.selectedDay,
    required this.dayTasks,
    required this.primary,
    required this.primarySoft,
    this.onOpenTask,
  });

  final DateTime selectedDay;
  final List<BoardTask> dayTasks;
  final Color primary;
  final Color primarySoft;
  final Future<void> Function(BoardTask task)? onOpenTask;

  static final _dayFmt = DateFormat('MMMM d, yyyy');

  Future<void> _open(BuildContext context, BoardTask task) async {
    if (onOpenTask != null) {
      await onOpenTask!(task);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TaskDetailsPage(
          taskId: task.id,
          task: task,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.event_available_rounded,
                size: 20,
                color: isDark ? Colors.white70 : AppColors.onSurface,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _dayFmt.format(selectedDay),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: isDark ? Colors.white : AppColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: primarySoft,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${dayTasks.length} tasks',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (dayTasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  l10n.noTasks,
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.4),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            )
          else
            ...dayTasks.map(
              (task) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TaskBoardCard(
                  task: task,
                  onTap: () => _open(context, task),
                  onSubtasks: () => _open(context, task),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
