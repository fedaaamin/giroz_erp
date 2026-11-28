import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/list/all_task_meta_chip.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class BoardSubtaskTile extends StatelessWidget {
  const BoardSubtaskTile({
    super.key,
    required this.subtask,
    this.onTap,
  });

  final TaskSubItem subtask;
  final VoidCallback? onTap;

  String _plainDescription(String raw) {
    final withoutTags = raw.replaceAll(RegExp(r'<[^>]*>'), ' ');
    return withoutTags.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final statusColor = TaskBoardCard.statusColor(subtask.status);
    final priority = subtask.priority.trim();
    final highPriority = priority == 'Urgent' || priority == 'High';
    final priorityColor = priority == 'Urgent'
        ? AppColors.danger
        : (priority == 'High' ? AppColors.accentAmber : AppColors.secondary);
    final description = _plainDescription(subtask.description);
    final fillColor = isDark ? scheme.surfaceContainerLow : Colors.white;
    final borderColor = scheme.outlineVariant.withValues(alpha: 0.45);

    return Material(
      color: fillColor,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(width: 4, color: statusColor),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subtask.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AllTaskMetaChip(
                          label: TaskBoardCard.statusLabel(
                            subtask.status,
                            context,
                          ),
                          color: statusColor,
                        ),
                        if (priority.isNotEmpty)
                          AllTaskMetaChip(
                            label: priority == 'Urgent'
                                ? l10n.urgent
                                : priority,
                            color: highPriority
                                ? priorityColor
                                : AppColors.secondary,
                          ),
                      ],
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (subtask.date.trim().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 14,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            subtask.date,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
