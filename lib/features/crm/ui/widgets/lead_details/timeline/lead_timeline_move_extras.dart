import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_stage_timeLine.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/notes/lead_file_row.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/notes/lead_note_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadTimelineMoveExtras extends StatelessWidget {
  const LeadTimelineMoveExtras({super.key, required this.entry});

  final LeadStageTimeLine entry;

  @override
  Widget build(BuildContext context) {
    final comments = [
      for (final comment in entry.comments)
        if (comment.text.isNotEmpty) comment,
    ];
    if (comments.isEmpty && entry.files.isEmpty) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (comments.isNotEmpty) ...[
            _label(l10n.crmTabNotes, scheme),
            for (final comment in comments)
              LeadNoteCard(
                text: comment.text,
                userName: comment.userName,
                createdAtLabel: comment.createdAtLabel,
              ),
          ],
          if (entry.files.isNotEmpty) ...[
            _label(l10n.crmTabFiles, scheme),
            for (final file in entry.files) LeadFileRow(file: file),
          ],
        ],
      ),
    );
  }
}

Widget _label(String text, ColorScheme scheme) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: scheme.onSurfaceVariant,
      ),
    ),
  );
}
