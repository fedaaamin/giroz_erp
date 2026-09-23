import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadTimelineMoveExtras extends StatelessWidget {
  const LeadTimelineMoveExtras({super.key, required this.entry});

  final LeadStageHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    if (entry.notes.isEmpty && entry.files.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (entry.notes.isNotEmpty) ...[
            Text(
              l10n.crmTabNotes,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            for (final note in entry.notes)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(note, style: const TextStyle(height: 1.35)),
              ),
          ],
          if (entry.files.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              l10n.crmTabFiles,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            for (final file in entry.files)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.attach_file_rounded,
                      size: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        file.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
