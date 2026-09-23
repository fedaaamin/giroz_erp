import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_move_group_header.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadFilesTab extends StatelessWidget {
  const LeadFilesTab({
    super.key,
    required this.lead,
  });

  final Lead lead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final groups = [
      for (final entry in lead.stageHistory)
        if (entry.files.isNotEmpty) entry,
    ];

    if (groups.isEmpty) {
      return Center(
        child: Text(
          l10n.crmNoFiles,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }

    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        for (final entry in groups) ...[
          LeadMoveGroupHeader(entry: entry),
          for (final file in entry.files)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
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
                  children: [
                    Icon(
                      Icons.attach_file_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        file.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}
