import 'package:equatable/equatable.dart';

class TaskItem extends Equatable {
  const TaskItem({
    required this.id,
    required this.title,
    required this.projectName,
    required this.assignee,
    required this.priority,
    required this.status,
    required this.dueDate,
  });

  final String id;
  final String title;
  final String projectName;
  final String assignee;
  final String priority;
  final String status;
  final DateTime dueDate;

  TaskItem copyWith({
    String? id,
    String? title,
    String? projectName,
    String? assignee,
    String? priority,
    String? status,
    DateTime? dueDate,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      projectName: projectName ?? this.projectName,
      assignee: assignee ?? this.assignee,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, projectName, assignee, priority, status, dueDate];
}
