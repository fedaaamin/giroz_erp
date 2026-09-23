import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_move_group_header.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadNotesTab extends StatelessWidget {
  const LeadNotesTab({
    super.key,
    required this.history,
    required this.onAddNote,
  });

  final List<LeadStageHistoryEntry> history;
  final VoidCallback onAddNote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final groups = [
      for (final entry in history)
        if (entry.notes.isNotEmpty) entry,
    ];

    return ListView(
      primary: false,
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
            for (final note in entry.notes)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? scheme.surfaceContainerLow
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Text(note, style: const TextStyle(height: 1.4)),
                ),
              ),
          ],
      ],
    );
  }
}
