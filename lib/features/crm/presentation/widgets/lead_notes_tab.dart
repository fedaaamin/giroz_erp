import 'package:flutter/material.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadNotesTab extends StatelessWidget {
  const LeadNotesTab({super.key, this.notes, required this.onAddNote});

  final String? notes;
  final VoidCallback onAddNote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = notes?.trim() ?? '';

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
        if (text.isEmpty)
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? scheme.surfaceContainerLow
                  : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            child: Text(text, style: const TextStyle(height: 1.4)),
          ),
      ],
    );
  }
}
