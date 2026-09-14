import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/task_assignees.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_assignee_chip.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskAssigneesField extends StatelessWidget {
  const TaskAssigneesField({
    super.key,
    required this.assignees,
    required this.onTap,
  });

  final List<String> assignees;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TaskFieldLabel(l10n.assignedTo),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 72,
                  height: 32,
                  child: Stack(
                    children: [
                      for (var i = 0; i < assignees.take(2).length; i++)
                        Positioned(
                          left: i * 20.0,
                          child: TaskAssigneeChip(
                            TaskAssignees.initials(assignees[i]),
                            i.isEven
                                ? AppColors.secondary
                                : AppColors.secondaryBright,
                            Colors.white,
                          ),
                        ),
                      Positioned(
                        left: 40,
                        child: TaskAssigneeChip(
                          '+',
                          scheme.onSurfaceVariant,
                          Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    assignees.join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Icon(Icons.expand_more_rounded, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
