import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/pages/task_details_page.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.tasks,
    this.onAdd,
    this.onOpenTask,
    this.embedded = true,
  });

  final List<BoardTask> tasks;
  final VoidCallback? onAdd;
  final Future<void> Function(BoardTask task)? onOpenTask;
  final bool embedded;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const _primary = AppColors.secondary;
  static const _primarySoft = Color(0xFFD8E2FF);

  late DateTime _focusedMonth;
  late DateTime _selectedDay;

  static final _monthFmt = DateFormat('MMMM yyyy');
  static final _dayFmt = DateFormat('MMMM d, yyyy');

  @override
  void initState() {
    super.initState();
    final now = DateTime(2026, 6, 9);
    _focusedMonth = DateTime(now.year, now.month);
    _selectedDay = now;
  }

  void _prevMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
    });
  }

  void _goToday() {
    final today = DateTime(2026, 6, 9);
    setState(() {
      _focusedMonth = DateTime(today.year, today.month);
      _selectedDay = today;
    });
  }

  void _selectDay(DateTime day) => setState(() => _selectedDay = day);

  List<BoardTask> _tasksOnDay(DateTime day) {
    return widget.tasks.where((t) {
      final d = t.calendarDay;
      if (d == null) return false;
      return d.year == day.year && d.month == day.month && d.day == day.day;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final monthFmt = DateFormat('MMMM yyyy', locale);
    final weekdays = List.generate(7, (i) {
      return DateFormat('EEE', locale).format(DateTime(2024, 1, 1 + i)).toUpperCase();
    });
    final dayTasks = _tasksOnDay(_selectedDay);
    final daysInMonth =
        DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstWeekday =
        DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday;
    final leading = firstWeekday - 1;
    final cellCount = leading + daysInMonth;
    final rows = (cellCount / 7).ceil();

    final body = ListView(
      padding: EdgeInsets.fromLTRB(16, 8, 16, widget.onAdd != null ? 88 : 24),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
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
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    color: isDark ? Colors.white70 : AppColors.onSurface,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      monthFmt.format(_focusedMonth),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: isDark ? Colors.white : AppColors.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _prevMonth,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    icon: const Icon(Icons.chevron_left_rounded, size: 22),
                  ),
                  Material(
                    color: _primarySoft,
                    borderRadius: BorderRadius.circular(99),
                    child: InkWell(
                      onTap: _goToday,
                      borderRadius: BorderRadius.circular(99),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Text(
                          l10n.today,
                          style: const TextStyle(
                            color: _primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _nextMonth,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    icon: const Icon(Icons.chevron_right_rounded, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: weekdays
                    .map(
                      (d) => Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              d,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: rows > 5 ? 0.68 : 0.74,
                ),
                itemCount: cellCount,
                itemBuilder: (context, index) {
                  if (index < leading) {
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.04),
                        ),
                      ),
                    );
                  }
                  final day = index - leading + 1;
                  final date = DateTime(
                    _focusedMonth.year,
                    _focusedMonth.month,
                    day,
                  );
                  final selected = date.year == _selectedDay.year &&
                      date.month == _selectedDay.month &&
                      date.day == _selectedDay.day;
                  final tasks = _tasksOnDay(date);
                  final overflow = tasks.length > 3 ? tasks.length - 3 : 0;

                  return InkWell(
                    onTap: () => _selectDay(date),
                    borderRadius: BorderRadius.circular(10),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.fromLTRB(2, 4, 2, 2),
                      decoration: BoxDecoration(
                        color: selected
                            ? _primary.withValues(alpha: 0.08)
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.04)
                                : scheme.surfaceContainerLow),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? _primary
                              : Colors.black.withValues(alpha: 0.08),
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
                                  color:
                                      selected ? _primary : Colors.transparent,
                                ),
                                child: Text(
                                  '$day',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    height: 1,
                                    color: selected
                                        ? Colors.white
                                        : (isDark
                                            ? Colors.white70
                                            : AppColors.onSurface),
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
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: TaskBoardCard.statusColor(
                                            t.status,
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
                                              ? _primary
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
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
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
                      _dayFmt.format(_selectedDay),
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
                          color: _primarySoft,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '${dayTasks.length} tasks',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _primary,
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
                      onTap: () => widget.onOpenTask != null
                          ? widget.onOpenTask!(task)
                          : Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => TaskDetailsPage(
                                  taskId: task.id,
                                  task: task,
                                ),
                              ),
                            ),
                      onSubtasks: () => widget.onOpenTask != null
                          ? widget.onOpenTask!(task)
                          : Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => TaskDetailsPage(
                                  taskId: task.id,
                                  task: task,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return Stack(
        children: [
          body,
          if (widget.onAdd != null)
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton(
                heroTag: null,
                onPressed: widget.onAdd,
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                child: const Icon(Icons.add_rounded),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: body,
      floatingActionButton: widget.onAdd == null
          ? null
          : FloatingActionButton(
              heroTag: null,
              onPressed: widget.onAdd,
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add_rounded),
            ),
    );
  }
}
