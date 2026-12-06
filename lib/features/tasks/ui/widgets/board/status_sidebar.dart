import 'package:flutter/material.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/status_strip.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card.dart';

class StatusSidebar extends StatelessWidget {
  const StatusSidebar({
    super.key,
    required this.statuses,
    required this.onTap,
    required this.onAccept,
    this.draggingId,
  });

  final List<TaskStatusSummary> statuses;
  final String? draggingId;
  final ValueChanged<TaskStatusSummary> onTap;
  final void Function(String taskId, TaskStatusSummary status) onAccept;

  String _label(TaskStatusSummary status, bool isArabic) {
    if (isArabic && status.nameAr.trim().isNotEmpty) {
      return status.nameAr.trim();
    }
    return status.name.trim();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final items = statuses;

    if (items.isEmpty) {
      return const SizedBox(width: 56);
    }

    return Container(
      width: 56,
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerLowest.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: StatusStrip(
                label: _label(items[i], isArabic),
                count: items[i].tasksCount,
                accent: parseTaskApiColor(
                  items[i].backGroundColor,
                  fallback: TaskBoardCard.statusColor(
                    TaskDashboardWidgetItem.mapStatus(items[i].name),
                  ),
                ),
                showBorder: i < items.length - 1,
                onTap: () => onTap(items[i]),
                onAccept: (id) => onAccept(id, items[i]),
              ),
            ),
        ],
      ),
    );
  }
}
