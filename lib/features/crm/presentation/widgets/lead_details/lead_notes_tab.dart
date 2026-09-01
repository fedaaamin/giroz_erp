import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_notes.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadNotesTab extends StatelessWidget {
  const LeadNotesTab({
    super.key,
    this.notes,
    required this.onAddNote,
    required this.onDeleteNote,
  });

  final String? notes;
  final VoidCallback onAddNote;
  final ValueChanged<int> onDeleteNote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final entries = LeadNotes.parse(notes);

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
        if (entries.isEmpty)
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
          ...List.generate(entries.length, (index) {
            final note = entries[index];
            final timestamp = LeadNotes.timestamp(note);
            final body = LeadNotes.bodyText(note);
            return Padding(
              padding: EdgeInsets.only(bottom: index == entries.length - 1 ? 0 : 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? scheme.surfaceContainerLow
                      : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (timestamp != null) ...[
                            Text(
                              timestamp,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          Text(body, style: const TextStyle(height: 1.4)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.delete,
                      onPressed: () => onDeleteNote(index),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
