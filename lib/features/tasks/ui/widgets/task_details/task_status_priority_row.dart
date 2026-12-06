import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_details_meta_tile.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_lookup_option_picker_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskStatusPriorityRow extends StatelessWidget {
  const TaskStatusPriorityRow({
    super.key,
    required this.status,
    required this.priority,
    required this.onStatusChanged,
    required this.onPriorityChanged,
    this.task,
    this.isEditing = false,
    this.lookup = const TaskProjectFiltersLookup(),
    this.statusId,
    this.priorityValue,
  });

  final String status;
  final String? priority;
  final ValueChanged<TaskProjectLookupOption> onStatusChanged;
  final ValueChanged<TaskProjectLookupOption> onPriorityChanged;
  final BoardTask? task;
  final bool isEditing;
  final TaskProjectFiltersLookup lookup;
  final String? statusId;
  final String? priorityValue;

  Future<void> _pickStatus(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final option = await showTaskLookupOptionPickerSheet(
      context: context,
      title: l10n.taskStatus,
      options: lookup.statuses,
      selectedValue: statusId,
      selectedText: status,
    );
    if (option == null) return;
    onStatusChanged(option);
  }

  Future<void> _pickPriority(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final option = await showTaskLookupOptionPickerSheet(
      context: context,
      title: l10n.taskPriority,
      options: lookup.priorities,
      selectedValue: priorityValue,
      selectedText: priority,
    );
    if (option == null) return;
    onPriorityChanged(option);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusLabel = status.trim().isNotEmpty
        ? status.trim()
        : (task?.statusName.trim().isNotEmpty == true
              ? task!.statusName.trim()
              : l10n.taskStatus);
    final statusColor = parseTaskApiColor(
      task?.statusBackGroundColor ?? '',
      fallback: task == null
          ? AppColors.secondary
          : TaskBoardCard.statusColor(task!.status),
    );
    final priorityLabel = (priority ?? task?.priority ?? '').trim();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TaskDetailsMetaTile(
            icon: Icons.flag_outlined,
            label: l10n.taskStatus,
            value: statusLabel,
            accent: statusColor,
            valueColor: statusColor,
            enabled: isEditing,
            onTap: isEditing ? () => _pickStatus(context) : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TaskDetailsMetaTile(
            icon: Icons.low_priority_rounded,
            label: l10n.taskPriority,
            value: priorityLabel.isEmpty ? '—' : priorityLabel,
            accent: AppColors.accentAmber,
            enabled: isEditing,
            onTap: isEditing ? () => _pickPriority(context) : null,
          ),
        ),
      ],
    );
  }
}
