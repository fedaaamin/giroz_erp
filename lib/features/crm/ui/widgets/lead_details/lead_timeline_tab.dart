import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_timeline_move_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadTimelineTab extends StatelessWidget {
  const LeadTimelineTab({super.key, required this.lead});

  final Lead lead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final history = lead.stageHistory;

    if (history.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.crmNoStageHistory,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }

    return ListView.separated(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: history.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return LeadTimelineMoveCard(
          entry: history[index],
          filled: index == 0,
          showLine: index != history.length - 1,
        );
      },
    );
  }
}
