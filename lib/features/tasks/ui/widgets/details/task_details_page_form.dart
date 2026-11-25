import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/task_activity_log.dart';
import 'package:giroz_erp/features/tasks/data/models/task_attachment.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/activity_note.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_activity_panel.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_assignees_field.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_attachments_picker.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_date_range_row.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_details_hero.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_details_panel.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_details_segment_tabs.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_field_decoration.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_field_label.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_status_priority_row.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_subtasks_section.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_time_tracking_row.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskDetailsPageForm extends StatelessWidget {
  const TaskDetailsPageForm({
    super.key,
    required this.task,
    required this.titleCtrl,
    required this.descCtrl,
    required this.estimateCtrl,
    required this.status,
    required this.priority,
    required this.startLabel,
    required this.dueLabel,
    required this.assignees,
    required this.attachments,
    required this.comments,
    this.activityLogs = const [],
    required this.tab,
    required this.tracking,
    required this.timerLabel,
    required this.subCount,
    required this.isEditing,
    required this.onStatusChanged,
    required this.onPriorityChanged,
    required this.onPickStart,
    required this.onPickDue,
    required this.onToggleTimer,
    required this.onPickAssignees,
    required this.onPickFile,
    required this.onTabChanged,
    required this.onAddNote,
    this.onEditNote,
    this.onDeleteNote,
    this.onDeleteFile,
  });

  final BoardTask? task;
  final TextEditingController titleCtrl;
  final TextEditingController descCtrl;
  final TextEditingController estimateCtrl;
  final String status;
  final String? priority;
  final String startLabel;
  final String dueLabel;
  final List<String> assignees;
  final List<TaskAttachment> attachments;
  final List<ActivityNote> comments;
  final List<TaskActivityLog> activityLogs;
  final int tab;
  final bool tracking;
  final String timerLabel;
  final int subCount;
  final bool isEditing;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<String?> onPriorityChanged;
  final VoidCallback onPickStart;
  final VoidCallback onPickDue;
  final VoidCallback onToggleTimer;
  final VoidCallback onPickAssignees;
  final VoidCallback onPickFile;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onAddNote;
  final ValueChanged<int>? onEditNote;
  final ValueChanged<int>? onDeleteNote;
  final ValueChanged<int>? onDeleteFile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 120),
      children: [
        TaskDetailsHero(task: task, titleCtrl: titleCtrl, isEditing: isEditing),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TaskDetailsPanel(
                child: Column(
                  children: [
                    TaskStatusPriorityRow(
                      task: task,
                      status: status,
                      priority: priority,
                      onStatusChanged: onStatusChanged,
                      onPriorityChanged: onPriorityChanged,
                    ),
                    const SizedBox(height: 14),
                    TaskDateRangeRow(
                      startLabel: startLabel,
                      dueLabel: dueLabel,
                      onPickStart: onPickStart,
                      onPickDue: onPickDue,
                      isEditing: isEditing,
                    ),
                    const SizedBox(height: 14),
                    TaskTimeTrackingRow(
                      timerLabel: timerLabel,
                      tracking: tracking,
                      onToggleTimer: onToggleTimer,
                      estimateController: estimateCtrl,
                      isEditing: isEditing,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TaskDetailsPanel(
                child: TaskAssigneesField(
                  assignees: assignees,
                  onTap: onPickAssignees,
                  isEditing: isEditing,
                ),
              ),
              const SizedBox(height: 12),
              TaskDetailsPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TaskFieldLabel(l10n.descriptionLabel),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 5,
                      readOnly: !isEditing,
                      decoration:
                          taskFieldDecoration(
                            context,
                            hint: l10n.addDescription,
                          ).copyWith(
                            fillColor: isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : AppColors.backgroundDeep,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: AppColors.secondary,
                                width: 1.4,
                              ),
                            ),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TaskDetailsPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TaskDetailsSegmentTabs(
                      subtasksLabel: l10n.subtasks,
                      activityLabel: l10n.crmTabTimeline,
                      attachmentsLabel: l10n.attachments,
                      subCount: subCount,
                      selectedIndex: tab,
                      onChanged: onTabChanged,
                    ),
                    const SizedBox(height: 14),
                    if (tab == 0)
                      TaskSubtasksSection(subtasks: task?.subtasks)
                    else if (tab == 1)
                      TaskActivityPanel(
                        comments: comments,
                        activityLogs: activityLogs,
                        isEditing: isEditing,
                        onAddNote: onAddNote,
                        onEditNote: onEditNote,
                        onDeleteNote: onDeleteNote,
                      )
                    else
                      TaskAttachmentsPicker(
                        attachments: attachments,
                        onPickFile: onPickFile,
                        isEditing: isEditing,
                        onDeleteFile: onDeleteFile,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
