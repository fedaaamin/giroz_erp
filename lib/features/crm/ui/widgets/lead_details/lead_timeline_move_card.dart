import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_timeline_move_extras.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadTimelineMoveCard extends StatelessWidget {
  const LeadTimelineMoveCard({
    super.key,
    required this.entry,
    required this.filled,
    required this.showLine,
  });

  final LeadStageHistoryEntry entry;
  final bool filled;
  final bool showLine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled
                    ? AppColors.secondaryBright
                    : scheme.surfaceContainerHigh,
                border: Border.all(color: scheme.surface, width: 2),
              ),
              child: Icon(
                Icons.swap_horiz_rounded,
                size: 14,
                color: filled ? Colors.white : scheme.onSurfaceVariant,
              ),
            ),
            if (showLine)
              Container(
                width: 2,
                height: 72,
                margin: const EdgeInsets.only(top: 4),
                color: scheme.outlineVariant,
              ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? scheme.surfaceContainerLow
                  : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.crmStageMovedTitle,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Text(
                      DateFormat('dd MMM yyyy • HH:mm').format(entry.movedAt),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.crmStageMovedBody(
                    entry.movedBy,
                    entry.fromDisplay,
                    entry.toDisplay,
                  ),
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                LeadTimelineMoveExtras(entry: entry),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
