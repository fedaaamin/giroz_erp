import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';

String formatBoardTaskDue(BoardTask task) {
  final d = task.dueAt ?? BoardTask.parseDueDate(task.dueDate);
  if (d == null) return task.dueDate;
  final mm = d.month.toString().padLeft(2, '0');
  final dd = d.day.toString().padLeft(2, '0');
  return '$mm/$dd/${d.year} 12:00 AM';
}

class TaskDashSnapshot {
  TaskDashSnapshot(List<BoardTask> tasks)
      : tasks = tasks,
        total = tasks.length,
        todo = tasks.where((t) => t.status == TaskBoardStatus.todo).length,
        inProgress =
            tasks.where((t) => t.status == TaskBoardStatus.inProgress).length,
        pending =
            tasks.where((t) => t.status == TaskBoardStatus.pending).length,
        done = tasks.where((t) => t.status == TaskBoardStatus.complete).length,
        urgent = tasks
            .where((t) => t.priority == 'Urgent' || t.priority == 'High')
            .toList();

  final List<BoardTask> tasks;
  final int total;
  final int todo;
  final int inProgress;
  final int pending;
  final int done;
  final List<BoardTask> urgent;

  double get progress => total == 0 ? 0.0 : done / total;
}
