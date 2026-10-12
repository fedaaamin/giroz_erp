import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_stage_timeLine.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/notes/lead_file_row.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/timeline/lead_move_group_header.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadFilesTab extends StatelessWidget {
  const LeadFilesTab({
    super.key,
    required this.moves,
  });

  final List<LeadStageTimeLine> moves;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final groups = [
      for (final entry in moves)
        if (entry.files.isNotEmpty) entry,
    ];

    if (groups.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            l10n.crmNoFiles,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        for (final entry in groups) ...[
          LeadMoveGroupHeader(entry: entry),
          for (final file in entry.files) LeadFileRow(file: file),
        ],
      ],
    );
  }
}
