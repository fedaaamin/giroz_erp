import 'package:giroz_erp/features/tasks/data/models/task_assignees.dart';

enum TaskBoardStatus { todo, inProgress, pending, complete }

class TaskSubItem {
  const TaskSubItem({
    required this.title,
    required this.description,
    this.id = '',
    this.status = TaskBoardStatus.todo,
    this.priority = 'Medium',
    this.date = '08-06-2026',
  });

  final String id;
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
    this.startDate = '',
    this.startAt,
    this.priority,
    this.progress,
    this.assignees = TaskAssignees.defaults,
    this.assigneeUserIds = const [],
    this.subtasks = const [],
    this.categoryPath,
    this.projectId,
    this.projectTitle = '',
    this.statusId = 0,
    this.statusBackGroundColor = '',
    this.statusFontColor = '',
    this.statusName = '',
    this.subTaskCount = 0,
    this.commentsCount = 0,
    this.canAddSub = true,
  });

  final String id;
  final String title;
  final String description;
  final TaskBoardStatus status;
  final String dueDate;
  final DateTime? dueAt;
  final String startDate;
  final DateTime? startAt;
  final String? priority;
  final int? progress;
  final List<String> assignees;
  /// API assignee `UserId` values when present.
  final List<String> assigneeUserIds;
  final List<TaskSubItem> subtasks;
  final String? categoryPath;
  final int? projectId;
  /// API `ProjectTitle` when present.
  final String projectTitle;
  /// API `StatusId` when present.
  final int statusId;
  /// API `StatusBackGroundColor` hex when present.
  final String statusBackGroundColor;
  /// API `StatusFontColor` hex when present.
  final String statusFontColor;
  final String statusName;
  /// API `SubTaskCount` when present.
  final int subTaskCount;
  /// API `CommentsCount` when present.
  final int commentsCount;
  /// API `CanAddSub` when present.
  final bool canAddSub;

  int get subtasksCount {
    if (subtasks.isNotEmpty) return subtasks.length;
    return subTaskCount;
  }

  /// Calendar placement — prefer `StartDate`, else `DueDate`.
  DateTime? get calendarDay {
    final start = startAt;
    if (start != null) {
      return DateTime(start.year, start.month, start.day);
    }
    final due = dueAt;
    if (due != null) {
      return DateTime(due.year, due.month, due.day);
    }
    final fromStartLabel = parseDueDate(startDate);
    if (fromStartLabel != null) return fromStartLabel;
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
    DateTime? startAt,
    String? startDate,
    String? title,
    String? description,
    String? priority,
    List<String>? assignees,
    List<String>? assigneeUserIds,
    String? categoryPath,
    int? projectId,
    String? projectTitle,
    int? statusId,
    String? statusBackGroundColor,
    String? statusFontColor,
    String? statusName,
    int? subTaskCount,
    int? commentsCount,
    bool? canAddSub,
  }) {
    return BoardTask(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      dueAt: dueAt ?? this.dueAt,
      startDate: startDate ?? this.startDate,
      startAt: startAt ?? this.startAt,
      priority: priority ?? this.priority,
      progress: progress ?? this.progress,
      assignees: assignees ?? this.assignees,
      assigneeUserIds: assigneeUserIds ?? this.assigneeUserIds,
      subtasks: subtasks ?? this.subtasks,
      categoryPath: categoryPath ?? this.categoryPath,
      projectId: projectId ?? this.projectId,
      projectTitle: projectTitle ?? this.projectTitle,
      statusId: statusId ?? this.statusId,
      statusBackGroundColor:
          statusBackGroundColor ?? this.statusBackGroundColor,
      statusFontColor: statusFontColor ?? this.statusFontColor,
      statusName: statusName ?? this.statusName,
      subTaskCount: subTaskCount ?? this.subTaskCount,
      commentsCount: commentsCount ?? this.commentsCount,
      canAddSub: canAddSub ?? this.canAddSub,
    );
  }
}
