import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/common/task_assignees.dart';

class TaskBoardInitialAvatar extends StatelessWidget {
  const TaskBoardInitialAvatar({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initials = TaskAssignees.initials(name);
    final hue = (name.hashCode.abs() % 360).toDouble();
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: HSLColor.fromAHSL(1, hue, 0.35, 0.88).toColor(),
      ),
      child: Text(
        initials,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: HSLColor.fromAHSL(1, hue, 0.45, 0.28).toColor(),
        ),
      ),
    );
  }
}
