import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_activity_log.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_attachment.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_comment.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_comment_reply.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/activity_note.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_activity_panel.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_assignees_field.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_attachments_picker.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_comments_panel.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_date_range_row.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_details_hero.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_details_panel.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_details_segment_tabs.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_field_decoration.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_field_label.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_status_priority_row.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_subtasks_section.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_time_tracking_row.dart';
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
    required this.apiComments,
    required this.comments,
    this.activityLogs = const [],
    required this.tab,
    required this.tracking,
    required this.timerLabel,
    required this.isEditing,
    this.lookup = const TaskProjectFiltersLookup(),
    this.statusId,
    this.priorityValue,
    required this.onStatusChanged,
    required this.onPriorityChanged,
    required this.onPickStart,
    required this.onPickDue,
    required this.onToggleTimer,
    required this.onPickAssignees,
    required this.onPickFile,
    required this.onTabChanged,
    required this.onAddNote,
    this.onAddComment,
    this.onEditComment,
    this.onDeleteComment,
    this.onAddReply,
    this.onEditReply,
    this.onDeleteReply,
    this.onAddSubtask,
    this.onEditNote,
    this.onDeleteNote,
    this.onDeleteFile,
    this.canAddSub = true,
  });

  final BoardTask? task;
  final bool canAddSub;
  final TextEditingController titleCtrl;
  final TextEditingController descCtrl;
  final TextEditingController estimateCtrl;
  final String status;
  final String? priority;
  final String startLabel;
  final String dueLabel;
  final List<String> assignees;
  final List<TaskAttachment> attachments;
  final List<TaskComment> apiComments;
  final List<ActivityNote> comments;
  final List<TaskActivityLog> activityLogs;
  final int tab;
  final bool tracking;
  final String timerLabel;
  final bool isEditing;
  final TaskProjectFiltersLookup lookup;
  final ValueChanged<TaskProjectLookupOption> onStatusChanged;
  final ValueChanged<TaskProjectLookupOption> onPriorityChanged;
  final String? statusId;
  final String? priorityValue;
  final VoidCallback onPickStart;
  final VoidCallback onPickDue;
  final VoidCallback onToggleTimer;
  final VoidCallback onPickAssignees;
  final VoidCallback onPickFile;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onAddNote;
  final VoidCallback? onAddComment;
  final ValueChanged<TaskComment>? onEditComment;
  final ValueChanged<TaskComment>? onDeleteComment;
  final ValueChanged<TaskComment>? onAddReply;
  final ValueChanged<TaskCommentReply>? onEditReply;
  final ValueChanged<TaskCommentReply>? onDeleteReply;
  final VoidCallback? onAddSubtask;
  final ValueChanged<int>? onEditNote;
  final ValueChanged<int>? onDeleteNote;
  final ValueChanged<int>? onDeleteFile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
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
                      isEditing: isEditing,
                      lookup: lookup,
                      statusId: statusId,
                      priorityValue: priorityValue,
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
              if (canAddSub) ...[
                const SizedBox(height: 12),
                TaskDetailsPanel(
                  child: TaskSubtasksSection(
                    subtasks: task?.subtasks,
                    onAddSubtask: onAddSubtask,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TaskDetailsPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TaskDetailsSegmentTabs(
                      commentsLabel: l10n.comments,
                      activityLabel: l10n.crmTabTimeline,
                      attachmentsLabel: l10n.attachments,
                      commentCount: apiComments.length,
                      selectedIndex: tab,
                      onChanged: onTabChanged,
                    ),
                    const SizedBox(height: 14),
                    if (tab == 0)
                      TaskCommentsPanel(
                        comments: apiComments,
                        onAddComment: onAddComment,
                        onEditComment: onEditComment,
                        onDeleteComment: onDeleteComment,
                        onAddReply: onAddReply,
                        onEditReply: onEditReply,
                        onDeleteReply: onDeleteReply,
                      )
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
