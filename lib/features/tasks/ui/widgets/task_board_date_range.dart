import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/list/all_task_date_range.dart';

class TaskBoardDateRange extends StatelessWidget {
  const TaskBoardDateRange({super.key, required this.task});

  final BoardTask task;

  @override
  Widget build(BuildContext context) {
    return AllTaskDateRange(
      startDate: task.startDate,
      dueDate: task.dueDate,
    );
  }
}
