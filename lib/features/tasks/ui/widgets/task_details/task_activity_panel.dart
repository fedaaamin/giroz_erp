import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_activity_log.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/activity_note.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_note_card_actions.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_tab_empty_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_tab_section_header.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_timeline_event_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskActivityPanel extends StatelessWidget {
  const TaskActivityPanel({
    super.key,
    required this.comments,
    required this.onAddNote,
    this.activityLogs = const [],
    this.isEditing = false,
    this.onEditNote,
    this.onDeleteNote,
  });

  final List<ActivityNote> comments;
  final List<TaskActivityLog> activityLogs;
  final VoidCallback onAddNote;
  final bool isEditing;
  final ValueChanged<int>? onEditNote;
  final ValueChanged<int>? onDeleteNote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final events = _buildEvents(l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TaskTabSectionHeader(
          title: l10n.crmTabTimeline,
          actionLabel: l10n.crmAddNote,
          onAction: isEditing ? onAddNote : null,
        ),
        const SizedBox(height: 16),
        if (events.isEmpty)
          TaskTabEmptyState(
            icon: Icons.timeline_outlined,
            message: l10n.crmNoStageHistory,
          )
        else
          for (var i = 0; i < events.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            TaskTimelineEventCard(
              title: events[i].title,
              body: events[i].body,
              at: events[i].at,
              kind: events[i].kind,
              filled: i == 0,
              showLine: i != events.length - 1,
              trailing: events[i].noteIndex == null
                  ? null
                  : TaskNoteCardActions(
                      onEdit: isEditing && onEditNote != null
                          ? () => onEditNote!(events[i].noteIndex!)
                          : null,
                      onDelete: isEditing && onDeleteNote != null
                          ? () => onDeleteNote!(events[i].noteIndex!)
                          : null,
                    ),
            ),
          ],
      ],
    );
  }

  List<_TaskTimelineItem> _buildEvents(AppLocalizations l10n) {
    final items = <_TaskTimelineItem>[];

    for (final log in activityLogs) {
      items.add(_itemFromLog(log, l10n));
    }

    for (var i = 0; i < comments.length; i++) {
      final note = comments[i];
      items.add(
        _TaskTimelineItem(
          title: l10n.crmAddComment,
          body: '${note.author}: ${note.text}',
          at: note.at,
          kind: TaskTimelineEventKind.note,
          noteIndex: i,
        ),
      );
    }

    items.sort((a, b) => b.at.compareTo(a.at));
    return items;
  }

  _TaskTimelineItem _itemFromLog(TaskActivityLog log, AppLocalizations l10n) {
    final at = log.createdAt ?? DateTime.now();
    final user = log.userName.trim().isEmpty ? '—' : log.userName.trim();
    final field = log.field.trim();
    final action = log.action.trim();
    final oldValue = log.taskOldValue.trim();
    final newValue = log.taskNewValue.trim();

    if (action.isNotEmpty && field.isEmpty) {
      final isCreated = action.toLowerCase().contains('created');
      return _TaskTimelineItem(
        title: isCreated ? l10n.crmStageCreatedTitle : action,
        body: isCreated ? '$user • $action' : action,
        at: at,
        kind: isCreated
            ? TaskTimelineEventKind.created
            : TaskTimelineEventKind.note,
      );
    }

    final kind = _kindForField(field);
    final title = field.isEmpty ? l10n.activityLogs : field;
    final body = _bodyForChange(user: user, oldValue: oldValue, newValue: newValue);

    return _TaskTimelineItem(
      title: title,
      body: body,
      at: at,
      kind: kind,
    );
  }

  TaskTimelineEventKind _kindForField(String field) {
    final lower = field.toLowerCase();
    if (lower.contains('attach')) return TaskTimelineEventKind.attachment;
    if (lower.contains('status')) return TaskTimelineEventKind.status;
    if (lower.contains('description') || lower.contains('comment')) {
      return TaskTimelineEventKind.note;
    }
    if (lower.isEmpty) return TaskTimelineEventKind.created;
    return TaskTimelineEventKind.field;
  }

  String _bodyForChange({
    required String user,
    required String oldValue,
    required String newValue,
  }) {
    if (oldValue.isEmpty && newValue.isEmpty) return user;
    if (oldValue.isEmpty) return '$user: $newValue';
    if (newValue.isEmpty) return '$user: $oldValue';
    return '$user: $oldValue → $newValue';
  }
}

class _TaskTimelineItem {
  const _TaskTimelineItem({
    required this.title,
    required this.body,
    required this.at,
    required this.kind,
    this.noteIndex,
  });

  final String title;
  final String body;
  final DateTime at;
  final TaskTimelineEventKind kind;
  final int? noteIndex;
}
