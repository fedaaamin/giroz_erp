import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/common/task_assignees.dart';

class MiniAvatar extends StatelessWidget {
  const MiniAvatar(this.name, {super.key});

  final String name;

  static const _colors = [
    Color(0xFF6063EE),
    Color(0xFFFD56A7),
    Color(0xFF2BB0ED),
    Color(0xFF27AB83),
    Color(0xFFF5A623),
  ];

  @override
  Widget build(BuildContext context) {
    final initials = TaskAssignees.initials(name);
    final color = _colors[name.hashCode.abs() % _colors.length];
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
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
