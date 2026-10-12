import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_stage_timeLine.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/timeline/lead_timeline_move_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadTimelineTab extends StatelessWidget {
  const LeadTimelineTab({super.key, required this.moves});

  final List<LeadStageTimeLine> moves;

  int _oldestHistoryIndex(List<LeadStageTimeLine> history) {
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

    if (moves.isEmpty) {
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

    final oldestIndex = _oldestHistoryIndex(moves);

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: moves.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return LeadTimelineMoveCard(
          entry: moves[index],
          filled: index == 0,
          showLine: index != moves.length - 1,
          isCreated: index == oldestIndex,
        );
      },
    );
  }
}
