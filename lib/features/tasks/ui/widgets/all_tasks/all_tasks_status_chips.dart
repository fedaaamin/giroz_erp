import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/status_filter_chip.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Status chips — prefers `GET /api/tasks/statuses` counts over page slice.
class AllTasksStatusChips extends StatelessWidget {
  const AllTasksStatusChips({
    super.key,
    required this.statuses,
    required this.statusesTotalCount,
    required this.tasks,
    required this.selectedStatusId,
    required this.selectedLegacyStatus,
    required this.onSelectStatusId,
    required this.onSelectLegacyStatus,
  });

  final List<TaskStatusSummary> statuses;
  final int statusesTotalCount;
  final List<BoardTask> tasks;
  final int? selectedStatusId;
  final TaskBoardStatus? selectedLegacyStatus;
  final ValueChanged<int?> onSelectStatusId;
  final ValueChanged<TaskBoardStatus?> onSelectLegacyStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (statuses.isNotEmpty) {
      final isArabic = Localizations.localeOf(context).languageCode == 'ar';
      return ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: statuses.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          if (i == 0) {
            return StatusFilterChip(
              label: l10n.allTasks,
              count: statusesTotalCount,
              selected: selectedStatusId == null,
              accent: AppColors.secondary,
              onTap: () => onSelectStatusId(null),
            );
          }
          final status = statuses[i - 1];
          final label = isArabic && status.nameAr.trim().isNotEmpty
              ? status.nameAr.trim()
              : status.name.trim();
          return StatusFilterChip(
            label: label,
            count: status.tasksCount,
            selected: selectedStatusId == status.id,
            accent: parseTaskApiColor(
              status.backGroundColor,
              fallback: AppColors.secondary,
            ),
            onTap: () => onSelectStatusId(status.id),
          );
        },
      );
    }

    final filters = <(TaskBoardStatus?, String, Color?)>[
      (null, l10n.allTasks, AppColors.secondary),
      (
        TaskBoardStatus.inProgress,
        l10n.inProgress,
        TaskBoardCard.statusColor(TaskBoardStatus.inProgress),
      ),
      (
        TaskBoardStatus.pending,
        l10n.pending,
        TaskBoardCard.statusColor(TaskBoardStatus.pending),
      ),
      (
        TaskBoardStatus.todo,
        l10n.statusTodo,
        TaskBoardCard.statusColor(TaskBoardStatus.todo),
      ),
      (
        TaskBoardStatus.complete,
        l10n.statusComplete,
        TaskBoardCard.statusColor(TaskBoardStatus.complete),
      ),
    ];

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filters.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, i) {
        final status = filters[i].$1;
        final count = status == null
            ? tasks.length
            : tasks.where((t) => t.status == status).length;
        return StatusFilterChip(
          label: filters[i].$2,
          count: count,
          selected: selectedLegacyStatus == status,
          accent: filters[i].$3,
          onTap: () => onSelectLegacyStatus(status),
        );
      },
    );
  }
}
