import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/calendar/presentation/widgets/calendar_day_cell.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class CalendarMonthCard extends StatelessWidget {
  const CalendarMonthCard({
    super.key,
    required this.focusedMonth,
    required this.selectedDay,
    required this.primary,
    required this.primarySoft,
    required this.tasksOnDay,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onGoToday,
    required this.onSelectDay,
  });

  final DateTime focusedMonth;
  final DateTime selectedDay;
  final Color primary;
  final Color primarySoft;
  final List<BoardTask> Function(DateTime day) tasksOnDay;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onGoToday;
  final void Function(DateTime day) onSelectDay;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final monthFmt = DateFormat('MMMM yyyy', locale);
    final weekdays = List.generate(7, (i) {
      return DateFormat('EEE', locale)
          .format(DateTime(2024, 1, 1 + i))
          .toUpperCase();
    });
    final daysInMonth =
        DateUtils.getDaysInMonth(focusedMonth.year, focusedMonth.month);
    final firstWeekday =
        DateTime(focusedMonth.year, focusedMonth.month, 1).weekday;
    final leading = firstWeekday - 1;
    final cellCount = leading + daysInMonth;
    final rows = (cellCount / 7).ceil();

    return Container(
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
                  monthFmt.format(focusedMonth),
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
                onPressed: onPrevMonth,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
                icon: const Icon(Icons.chevron_left_rounded, size: 22),
              ),
              Material(
                color: primarySoft,
                borderRadius: BorderRadius.circular(99),
                child: InkWell(
                  onTap: onGoToday,
                  borderRadius: BorderRadius.circular(99),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Text(
                      l10n.today,
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: onNextMonth,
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
                focusedMonth.year,
                focusedMonth.month,
                day,
              );
              final selected = date.year == selectedDay.year &&
                  date.month == selectedDay.month &&
                  date.day == selectedDay.day;
              return CalendarDayCell(
                day: day,
                selected: selected,
                isDark: isDark,
                scheme: scheme,
                tasks: tasksOnDay(date),
                primary: primary,
                onTap: () => onSelectDay(date),
              );
            },
          ),
        ],
      ),
    );
  }
}
