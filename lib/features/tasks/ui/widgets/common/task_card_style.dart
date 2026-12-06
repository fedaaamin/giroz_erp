import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card.dart';

final _htmlTagPattern = RegExp(r'<[^>]*>');
final _whitespacePattern = RegExp(r'\s+');

String stripTaskHtml(String raw) {
  final withoutTags = raw.replaceAll(_htmlTagPattern, ' ');
  return withoutTags.replaceAll(_whitespacePattern, ' ').trim();
}

bool isHighTaskPriority(String priority) =>
    priority == 'Urgent' || priority == 'High';

Color taskPriorityAccent(String priority) {
  if (priority == 'Urgent') return AppColors.danger;
  if (priority == 'High') return AppColors.accentAmber;
  return AppColors.secondary;
}

class TaskCardStatusStyle {
  const TaskCardStatusStyle({
    required this.background,
    required this.foreground,
    required this.label,
  });

  final Color background;
  final Color foreground;
  final String label;

  factory TaskCardStatusStyle.fromTask(
    BoardTask task,
    BuildContext context,
  ) {
    final background = parseTaskApiColor(
      task.statusBackGroundColor,
      fallback: TaskBoardCard.statusColor(task.status),
    );
    final foreground = parseTaskApiColor(
      task.statusFontColor,
      fallback: background,
    );
    final label = task.statusName.trim().isNotEmpty
        ? task.statusName.trim()
        : TaskBoardCard.statusLabel(task.status, context);
    return TaskCardStatusStyle(
      background: background,
      foreground: foreground,
      label: label,
    );
  }
}
