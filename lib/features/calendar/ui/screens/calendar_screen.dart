import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/calendar/ui/widgets/calendar_day_agenda.dart';
import 'package:giroz_erp/features/calendar/ui/widgets/calendar_month_card.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.tasks,
    this.onAdd,
    this.onOpenTask,
    this.onRefresh,
    this.refreshing = false,
    this.embedded = true,
  });

  final List<BoardTask> tasks;
  final VoidCallback? onAdd;
  final Future<void> Function(BoardTask task)? onOpenTask;
  final Future<void> Function()? onRefresh;
  final bool refreshing;
  final bool embedded;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const _primary = AppColors.secondary;
  static const _primarySoft = Color(0xFFD8E2FF);

  late DateTime _focusedMonth;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _focusedMonth = DateTime(today.year, today.month);
    _selectedDay = today;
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
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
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
    final body = AppPullRefresh(
      refreshing: widget.refreshing,
      showProgressLine: false,
      onRefresh: () async {
        await widget.onRefresh?.call();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 8, 16, widget.onAdd != null ? 88 : 24),
        children: [
          CalendarMonthCard(
            focusedMonth: _focusedMonth,
            selectedDay: _selectedDay,
            primary: _primary,
            primarySoft: _primarySoft,
            tasksOnDay: _tasksOnDay,
            onPrevMonth: _prevMonth,
            onNextMonth: _nextMonth,
            onGoToday: _goToday,
            onSelectDay: _selectDay,
          ),
          const SizedBox(height: 16),
          CalendarDayAgenda(
            selectedDay: _selectedDay,
            dayTasks: _tasksOnDay(_selectedDay),
            primary: _primary,
            primarySoft: _primarySoft,
            onOpenTask: widget.onOpenTask,
          ),
        ],
      ),
    );

    if (widget.embedded) {
      return Stack(children: [body]);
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
