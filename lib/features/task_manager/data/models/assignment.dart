import 'package:equatable/equatable.dart';

class Assignment extends Equatable {
  const Assignment({
    required this.id,
    required this.taskTitle,
    required this.assignee,
    required this.role,
    required this.status,
    required this.assignedAt,
  });

  final String id;
  final String taskTitle;
  final String assignee;
  final String role;
  final String status;
  final DateTime assignedAt;

  Assignment copyWith({
    String? id,
    String? taskTitle,
    String? assignee,
    String? role,
    String? status,
    DateTime? assignedAt,
  }) {
    return Assignment(
      id: id ?? this.id,
      taskTitle: taskTitle ?? this.taskTitle,
      assignee: assignee ?? this.assignee,
      role: role ?? this.role,
      status: status ?? this.status,
      assignedAt: assignedAt ?? this.assignedAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, taskTitle, assignee, role, status, assignedAt];
}
