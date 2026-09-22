import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/domain/entities/task_assignees.dart';

class TaskBoardInitialAvatar extends StatelessWidget {
  const TaskBoardInitialAvatar({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initials = TaskAssignees.initials(name);
    final isFirst = name == TaskAssignees.defaults.first;
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFirst ? const Color(0xFFD8E2FF) : const Color(0xFFDAE2FD),
      ),
      child: Text(
        initials,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: isFirst ? const Color(0xFF001A42) : const Color(0xFF131B2E),
        ),
      ),
    );
  }
}
