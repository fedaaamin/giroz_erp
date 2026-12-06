import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskDetailsHero extends StatelessWidget {
  const TaskDetailsHero({
    super.key,
    required this.task,
    required this.titleCtrl,
    this.isEditing = false,
  });

  final BoardTask? task;
  final TextEditingController titleCtrl;
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = parseTaskApiColor(
      task?.statusBackGroundColor ?? '',
      fallback: task == null
          ? AppColors.secondary
          : TaskBoardCard.statusColor(task!.status),
    );
    final statusFont = parseTaskApiColor(
      task?.statusFontColor ?? '',
      fallback: Colors.white,
    );
    final statusLabel = (task?.statusName.trim().isNotEmpty ?? false)
        ? task!.statusName.trim()
        : (task == null
              ? l10n.taskDetails
              : TaskBoardCard.statusLabel(task!.status, context));
    final priority = task?.priority?.trim() ?? '';
    final projectTitle = task?.projectTitle.trim() ?? '';

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 48),
          decoration: BoxDecoration(
            color: statusColor,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(28),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.2),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(
                  task == null
                      ? Icons.assignment_outlined
                      : TaskBoardCard.statusIcon(task!.status),
                  color: statusFont,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (projectTitle.isNotEmpty) ...[
                      Text(
                        projectTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusFont.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: statusFont,
                      ),
                    ),
                    if (priority.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        priority,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusFont.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -28),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A222D) : Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: TextFormField(
              controller: titleCtrl,
              readOnly: !isEditing,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                height: 1.25,
                letterSpacing: -0.3,
                color: isDark ? Colors.white : AppColors.onSurface,
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.required : null,
              decoration: InputDecoration(
                hintText: l10n.titleLabel,
                hintStyle: TextStyle(
                  color: isDark ? Colors.white38 : AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.only(left: 10, top: 15),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
