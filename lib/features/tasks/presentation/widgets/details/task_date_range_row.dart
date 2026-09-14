import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_decoration.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskDateRangeRow extends StatelessWidget {
  const TaskDateRangeRow({
    super.key,
    required this.startLabel,
    required this.dueLabel,
    required this.onPickStart,
    required this.onPickDue,
  });

  final String startLabel;
  final String dueLabel;
  final VoidCallback onPickStart;
  final VoidCallback onPickDue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TaskFieldLabel(l10n.startDate),
              const SizedBox(height: 6),
              InkWell(
                onTap: onPickStart,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: taskFieldDecoration(
                    context,
                    suffix: const Icon(
                      Icons.calendar_today_rounded,
                      size: 20,
                    ),
                  ),
                  child: Text(
                    startLabel,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TaskFieldLabel(l10n.dueDate),
              const SizedBox(height: 6),
              InkWell(
                onTap: onPickDue,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: taskFieldDecoration(
                    context,
                    errorStyle: true,
                    suffix: const Icon(
                      Icons.event_busy_rounded,
                      size: 20,
                      color: AppColors.danger,
                    ),
                  ),
                  child: Text(
                    dueLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
