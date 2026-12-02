import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/journey_summary_divider.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/journey_summary_metric.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_sync_chip.dart';

/// Single soft strip: visits / tasks / safe + sync.
class JourneySummaryBar extends StatelessWidget {
  const JourneySummaryBar({
    super.key,
    required this.visitsLabel,
    required this.tasksLabel,
    required this.safeLabel,
    required this.syncedAt,
    required this.l10n,
    required this.onSync,
  });

  final String visitsLabel;
  final String tasksLabel;
  final String safeLabel;
  final DateTime? syncedAt;
  final TrackerL10n l10n;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: TrackerCard(
        soft: false,
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: JourneySummaryMetric(
                    icon: Icons.storefront_rounded,
                    value: visitsLabel,
                    label: l10n.visits,
                    color: AppColors.secondary,
                  ),
                ),
                const JourneySummaryDivider(),
                Expanded(
                  child: JourneySummaryMetric(
                    icon: Icons.assignment_outlined,
                    value: tasksLabel,
                    label: l10n.assignedTasks,
                    color: AppColors.accentAmber,
                  ),
                ),
                const JourneySummaryDivider(),
                Expanded(
                  child: JourneySummaryMetric(
                    icon: Icons.lock_outline_rounded,
                    value: safeLabel,
                    label: l10n.empSafe,
                    color: AppColors.accentGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TrackerSyncChip(
                syncedAt: syncedAt,
                l10n: l10n,
                onSync: onSync,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
