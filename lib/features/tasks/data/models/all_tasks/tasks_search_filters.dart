import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';

class TasksSearchFilters {
  const TasksSearchFilters({
    this.query = '',
    this.user,
    this.status,
    this.priority,
    this.start,
    this.end,
  });

  final String query;
  final String? user;
  final TaskBoardStatus? status;
  final String? priority;
  final DateTime? start;
  final DateTime? end;

  static const empty = TasksSearchFilters();

  bool get isEmpty =>
      query.trim().isEmpty &&
      user == null &&
      status == null &&
      priority == null &&
      start == null &&
      end == null;

  List<BoardTask> apply(List<BoardTask> tasks) {
    if (isEmpty) return tasks;
    final q = query.trim().toLowerCase();
    return tasks
        .where((t) {
          if (q.isNotEmpty) {
            final hay = '${t.title} ${t.description} ${t.categoryPath ?? ''}'
                .toLowerCase();
            if (!hay.contains(q)) return false;
          }
          if (user != null && !t.assignees.contains(user)) return false;
          if (status != null && t.status != status) return false;
          if (priority != null) {
            final p = t.priority ?? 'Medium';
            if (p != priority) return false;
          }
          final day = t.calendarDay ?? t.dueAt;
          if (start != null && day != null && day.isBefore(start!)) {
            return false;
          }
          if (end != null && day != null && day.isAfter(end!)) return false;
          if ((start != null || end != null) && day == null) return false;
          return true;
        })
        .toList(growable: false);
  }
}
