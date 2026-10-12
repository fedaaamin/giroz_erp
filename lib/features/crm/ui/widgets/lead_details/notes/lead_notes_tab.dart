import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_move_comment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_stage_timeLine.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/timeline/lead_move_group_header.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/notes/lead_note_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadNotesTab extends StatelessWidget {
  const LeadNotesTab({
    super.key,
    required this.history,
    required this.onAddNote,
    this.onEditComment,
    this.onDeleteComment,
  });

  final List<LeadStageTimeLine> history;
  final VoidCallback onAddNote;
  final ValueChanged<LeadMoveComment>? onEditComment;
  final ValueChanged<LeadMoveComment>? onDeleteComment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final groups = [
      for (final entry in history)
        if (_hasNotes(entry)) entry,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.crmPrivateNotes,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onAddNote,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.crmAddNote),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (groups.isEmpty)
          Opacity(
            opacity: 0.6,
            child: Column(
              children: [
                Icon(
                  Icons.sticky_note_2_outlined,
                  size: 48,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.crmNoNotesYet,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          )
        else
          for (final entry in groups) ...[
            LeadMoveGroupHeader(entry: entry),
            for (final comment in entry.comments)
              if (comment.text.isNotEmpty)
                LeadNoteCard(
                  text: comment.text,
                  userName: comment.userName,
                  createdAtLabel: comment.createdAtLabel,
                  onEdit: _commentAction(comment, onEditComment),
                  onDelete: _commentAction(comment, onDeleteComment),
                ),
          ],
      ],
    );
  }
}

VoidCallback? _commentAction(
  LeadMoveComment comment,
  ValueChanged<LeadMoveComment>? action,
) {
  if (action == null || comment.id.trim().isEmpty) return null;
  return () => action(comment);
}

bool _hasNotes(LeadStageTimeLine entry) {
  return entry.comments.any((comment) => comment.text.isNotEmpty);
}
