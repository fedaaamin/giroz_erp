import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/domain/entities/task_assignees.dart';

class MiniAvatar extends StatelessWidget {
  const MiniAvatar(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initials = TaskAssignees.initials(name);
    final isFirst = name == TaskAssignees.defaults.first;
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFirst ? const Color(0xFF6063EE) : const Color(0xFFFD56A7),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Text(
        initials,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}
