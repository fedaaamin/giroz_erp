import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_timeline_move_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadTimelineTab extends StatelessWidget {
  const LeadTimelineTab({super.key, required this.lead});

  final Lead lead;

  int _oldestHistoryIndex(List<LeadStageHistoryEntry> history) {
    var oldestIndex = 0;
    for (var index = 1; index < history.length; index++) {
      if (history[index].movedAt.isBefore(history[oldestIndex].movedAt)) {
        oldestIndex = index;
      }
    }
    return oldestIndex;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final history = lead.stageHistory;

    if (history.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            l10n.crmNoStageHistory,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ],
      );
    }

    final oldestIndex = _oldestHistoryIndex(history);

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: history.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return LeadTimelineMoveCard(
          entry: history[index],
          filled: index == 0,
          showLine: index != history.length - 1,
          isCreated: index == oldestIndex,
        );
      },
    );
  }
}
