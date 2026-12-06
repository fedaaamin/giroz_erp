import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_details_meta_tile.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskDateRangeRow extends StatelessWidget {
  const TaskDateRangeRow({
    super.key,
    required this.startLabel,
    required this.dueLabel,
    required this.onPickStart,
    required this.onPickDue,
    this.isEditing = false,
  });

  final String startLabel;
  final String dueLabel;
  final VoidCallback onPickStart;
  final VoidCallback onPickDue;
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TaskDetailsMetaTile(
            icon: Icons.calendar_today_outlined,
            label: l10n.startDate,
            value: startLabel,
            accent: AppColors.secondary,
            enabled: isEditing,
            onTap: onPickStart,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TaskDetailsMetaTile(
            icon: Icons.event_outlined,
            label: l10n.dueDate,
            value: dueLabel,
            accent: AppColors.danger,
            valueColor: AppColors.danger,
            enabled: isEditing,
            onTap: onPickDue,
          ),
        ),
      ],
    );
  }
}
