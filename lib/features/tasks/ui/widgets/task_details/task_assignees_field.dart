import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/common/task_assignees.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_assignee_chip.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_field_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskAssigneesField extends StatelessWidget {
  const TaskAssigneesField({
    super.key,
    required this.assignees,
    required this.onTap,
    this.isEditing = false,
  });

  final List<String> assignees;
  final VoidCallback onTap;
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TaskFieldLabel(l10n.assignedTo),
        const SizedBox(height: 6),
        Material(
          color: isDark ? const Color(0xFF1E2632) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.07)
                      : const Color(0xFFEBEEF5),
                ),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(
                        alpha: isDark ? 0.2 : 0.1,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.people_outline_rounded,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: assignees.isEmpty
                        ? 0
                        : (28.0 + ((assignees.take(3).length - 1) * 16.0)),
                    height: 28,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (var i = 0; i < assignees.take(3).length; i++)
                          Positioned(
                            left: i * 16.0,
                            child: TaskAssigneeChip(
                              TaskAssignees.initials(assignees[i]),
                              i.isEven
                                  ? AppColors.secondary
                                  : AppColors.secondaryBright,
                              Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (assignees.isNotEmpty) const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      assignees.isEmpty ? '—' : assignees.join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.onSurface,
                      ),
                    ),
                  ),
                  Icon(
                    isEditing
                        ? Icons.edit_outlined
                        : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: isDark
                        ? Colors.white30
                        : const Color(0xFFB7BFC9),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
