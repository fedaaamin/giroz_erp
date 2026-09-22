import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/activity_note.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_activity_panel.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_assignees_field.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_attachments_picker.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_date_range_row.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_detail_tab.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_details_breadcrumb.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_decoration.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_label.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_status_priority_row.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_subtasks_section.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_time_tracking_row.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskDetailsPageForm extends StatelessWidget {
  const TaskDetailsPageForm({
    super.key,
    required this.task,
    required this.titleCtrl,
    required this.descCtrl,
    required this.estimateCtrl,
    required this.commentCtrl,
    required this.status,
    required this.priority,
    required this.startLabel,
    required this.dueLabel,
    required this.assignees,
    required this.fileName,
    required this.comments,
    required this.tab,
    required this.tracking,
    required this.timerLabel,
    required this.subCount,
    required this.onStatusChanged,
    required this.onPriorityChanged,
    required this.onPickStart,
    required this.onPickDue,
    required this.onToggleTimer,
    required this.onPickAssignees,
    required this.onPickFile,
    required this.onTabChanged,
    required this.onSubmitComment,
  });

  final BoardTask? task;
  final TextEditingController titleCtrl;
  final TextEditingController descCtrl;
  final TextEditingController estimateCtrl;
  final TextEditingController commentCtrl;
  final String status;
  final String? priority;
  final String startLabel;
  final String dueLabel;
  final List<String> assignees;
  final String? fileName;
  final List<ActivityNote> comments;
  final int tab;
  final bool tracking;
  final String timerLabel;
  final int subCount;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<String?> onPriorityChanged;
  final VoidCallback onPickStart;
  final VoidCallback onPickDue;
  final VoidCallback onToggleTimer;
  final VoidCallback onPickAssignees;
  final VoidCallback onPickFile;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onSubmitComment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
      children: [
        TaskDetailsBreadcrumb(
          parentLabel: 'test sub 1',
          taskTitle: task?.title ?? 'task s 1',
        ),
        TaskFieldLabel(l10n.titleLabel),
        const SizedBox(height: 6),
        TextFormField(
          controller: titleCtrl,
          style: const TextStyle(fontSize: 16),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? l10n.required : null,
          decoration: taskFieldDecoration(context),
        ),
        const SizedBox(height: 20),
        TaskStatusPriorityRow(
          status: status,
          priority: priority,
          onStatusChanged: onStatusChanged,
          onPriorityChanged: onPriorityChanged,
        ),
        const SizedBox(height: 16),
        TaskDateRangeRow(
          startLabel: startLabel,
          dueLabel: dueLabel,
          onPickStart: onPickStart,
          onPickDue: onPickDue,
        ),
        const SizedBox(height: 16),
        TaskTimeTrackingRow(
          timerLabel: timerLabel,
          tracking: tracking,
          onToggleTimer: onToggleTimer,
          estimateController: estimateCtrl,
        ),
        const SizedBox(height: 16),
        TaskAssigneesField(
          assignees: assignees,
          onTap: onPickAssignees,
        ),
        const SizedBox(height: 16),
        TaskFieldLabel(l10n.descriptionLabel),
        const SizedBox(height: 6),
        TextFormField(
          controller: descCtrl,
          maxLines: 4,
          decoration: taskFieldDecoration(context, hint: l10n.addDescription),
        ),
        const SizedBox(height: 20),
        Divider(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        Row(
          children: [
            TaskDetailTab(
              label: l10n.subtasks,
              badge: '$subCount',
              selected: tab == 0,
              onTap: () => onTabChanged(0),
            ),
            const SizedBox(width: 20),
            TaskDetailTab(
              label: l10n.attachments,
              selected: tab == 1,
              onTap: () => onTabChanged(1),
            ),
          ],
        ),
        Divider(
          height: 1,
          color: scheme.outlineVariant.withValues(alpha: 0.6),
        ),
        const SizedBox(height: 14),
        if (tab == 0)
          TaskSubtasksSection(subtasks: task?.subtasks)
        else
          TaskAttachmentsPicker(
            fileName: fileName,
            onPickFile: onPickFile,
          ),
        const SizedBox(height: 24),
        TaskActivityPanel(
          comments: comments,
          commentController: commentCtrl,
          onSubmitComment: onSubmitComment,
        ),
      ],
    );
  }
}
