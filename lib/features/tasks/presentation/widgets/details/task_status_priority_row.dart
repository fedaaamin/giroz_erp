import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_decoration.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskStatusPriorityRow extends StatelessWidget {
  const TaskStatusPriorityRow({
    super.key,
    required this.status,
    required this.priority,
    required this.onStatusChanged,
    required this.onPriorityChanged,
  });

  final String status;
  final String? priority;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<String?> onPriorityChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TaskFieldLabel(l10n.taskStatus),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: status,
                decoration: taskFieldDecoration(context),
                items: [
                  DropdownMenuItem(
                    value: 'TODO',
                    child: Text(l10n.statusTodo),
                  ),
                  DropdownMenuItem(
                    value: 'IN PROGRESS',
                    child: Text(l10n.inProgress),
                  ),
                  DropdownMenuItem(
                    value: 'PENDING',
                    child: Text(l10n.pending),
                  ),
                  DropdownMenuItem(
                    value: 'DONE',
                    child: Text(l10n.statusDone),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) onStatusChanged(v);
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TaskFieldLabel(l10n.taskPriority),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: priority,
                hint: Text(l10n.chooseTaskPriority),
                decoration: taskFieldDecoration(context),
                items: [
                  DropdownMenuItem(
                    value: 'Low',
                    child: Text(l10n.low),
                  ),
                  DropdownMenuItem(
                    value: 'Medium',
                    child: Text(l10n.medium),
                  ),
                  DropdownMenuItem(
                    value: 'High',
                    child: Text(l10n.high),
                  ),
                ],
                onChanged: onPriorityChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
