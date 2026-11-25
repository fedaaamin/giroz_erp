import 'package:flutter/material.dart';

class TaskDashboardCompletionRing extends StatelessWidget {
  const TaskDashboardCompletionRing({
    super.key,
    required this.doneTasks,
    required this.totalTasks,
    this.size = 58,
    this.strokeWidth = 4.5,
  });

  final int doneTasks;
  final int totalTasks;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final progress = totalTasks <= 0
        ? 0.0
        : (doneTasks / totalTasks).clamp(0.0, 1.0);
    final percent = totalTasks <= 0 ? 0 : (progress * 100).round();

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: strokeWidth,
              strokeCap: StrokeCap.round,
              backgroundColor: Colors.white.withValues(alpha: 0.22),
              color: Colors.white,
            ),
          ),
          Text(
            '$percent%',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
