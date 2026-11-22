import 'package:giroz_erp/features/tasks/data/models/task_assignees.dart';

enum TaskBoardStatus { todo, inProgress, pending, complete }

class TaskSubItem {
  const TaskSubItem({
    required this.title,
    required this.description,
    this.status = TaskBoardStatus.todo,
    this.priority = 'Medium',
    this.date = '08-06-2026',
  });

  final String title;
  final String description;
  final TaskBoardStatus status;
  final String priority;
  final String date;
}

class BoardTask {
  const BoardTask({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.dueDate,
    this.dueAt,
    this.priority,
    this.progress,
    this.assignees = TaskAssignees.defaults,
    this.subtasks = const [],
    this.categoryPath,
    this.projectId,
  });

  final String id;
  final String title;
  final String description;
  final TaskBoardStatus status;
  final String dueDate;
  final DateTime? dueAt;
  final String? priority;
  final int? progress;
  final List<String> assignees;
  final List<TaskSubItem> subtasks;
  final String? categoryPath;
  final int? projectId;

  int get subtasksCount => subtasks.isEmpty ? 0 : subtasks.length;

  DateTime? get calendarDay {
    if (dueAt != null) {
      return DateTime(dueAt!.year, dueAt!.month, dueAt!.day);
    }
    return parseDueDate(dueDate);
  }

  static DateTime? parseDueDate(String due) {
    if (due.toLowerCase() == 'tomorrow') {
      return DateTime(2026, 6, 10);
    }
    final parts = due.split(RegExp(r'[-/]'));
    if (parts.length != 3) return null;
    final a = int.tryParse(parts[0]);
    final b = int.tryParse(parts[1]);
    final c = int.tryParse(parts[2]);
    if (a == null || b == null || c == null) return null;
    if (due.contains('/')) {
      return DateTime(c, a, b);
    }
    return DateTime(c, b, a);
  }

  BoardTask copyWith({
    TaskBoardStatus? status,
    int? progress,
    List<TaskSubItem>? subtasks,
    DateTime? dueAt,
    String? dueDate,
    String? title,
    String? description,
    String? priority,
    List<String>? assignees,
    String? categoryPath,
    int? projectId,
  }) {
    return BoardTask(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      dueAt: dueAt ?? this.dueAt,
      priority: priority ?? this.priority,
      progress: progress ?? this.progress,
      assignees: assignees ?? this.assignees,
      subtasks: subtasks ?? this.subtasks,
      categoryPath: categoryPath ?? this.categoryPath,
      projectId: projectId ?? this.projectId,
    );
  }
}
