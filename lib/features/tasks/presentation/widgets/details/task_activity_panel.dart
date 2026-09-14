import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/task_assignees.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/activity_note.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_decoration.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_label.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_log_row.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class TaskActivityPanel extends StatelessWidget {
  const TaskActivityPanel({
    super.key,
    required this.comments,
    required this.commentController,
    required this.onSubmitComment,
  });

  final List<ActivityNote> comments;
  final TextEditingController commentController;
  final VoidCallback onSubmitComment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.secondary,
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            child: Text(
              l10n.activityLogs,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: Colors.white,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TaskLogRow(
                  letter: TaskAssignees.initials(
                    TaskAssignees.defaults.first,
                  ),
                  bg: AppColors.secondary,
                  fg: Colors.white,
                  rich: TextSpan(
                    children: [
                      TextSpan(
                        text: TaskAssignees.defaults.first,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(text: ' ${l10n.taskCreatedLogSuffix}'),
                    ],
                  ),
                  time: '2026-06-08 • 09:45 AM',
                ),
                const SizedBox(height: 12),
                TaskLogRow(
                  letter: TaskAssignees.initials('Michael Chen'),
                  bg: AppColors.secondaryBright,
                  fg: Colors.white,
                  rich: TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Michael Chen',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(text: ' ${l10n.taskStatusUpdatedTo} '),
                      TextSpan(
                        text: l10n.inProgress,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondaryBright,
                        ),
                      ),
                    ],
                  ),
                  time: 'Today • 10:20 AM',
                ),
                for (final note in comments) ...[
                  const SizedBox(height: 12),
                  TaskLogRow(
                    letter: TaskAssignees.initials(note.author),
                    bg: AppColors.secondary,
                    fg: Colors.white,
                    rich: TextSpan(
                      children: [
                        TextSpan(
                          text: note.author,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(text: ': ${note.text}'),
                      ],
                    ),
                    time: DateFormat('MMM d • hh:mm a').format(note.at),
                  ),
                ],
                const SizedBox(height: 16),
                TaskFieldLabel(l10n.crmAddComment),
                const SizedBox(height: 6),
                TextField(
                  controller: commentController,
                  maxLines: 2,
                  decoration: taskFieldDecoration(context),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: onSubmitComment,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondaryBright,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      l10n.submit,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
