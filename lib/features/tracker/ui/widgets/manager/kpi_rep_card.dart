import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_status_chip.dart';

/// One salesman row on the KPI dashboard.
class KpiRepCard extends StatelessWidget {
  const KpiRepCard({
    super.key,
    required this.rep,
    required this.onTap,
    required this.onItineraryTap,
  });

  final RepDayStats rep;
  final VoidCallback onTap;
  final VoidCallback onItineraryTap;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final name = rep.label(l10n.isAr);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return ManagerCard(
      onTap: onTap,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        isThreeLine: rep.hasSupervisorItinerary,
        leading: TrackerUi.iconBubble(
          icon: Icons.person_rounded,
          color: AppColors.secondary,
        ),
        title: Text(
          name,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: isDark ? scheme.onSurface : AppColors.onSurface,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${rep.visitsDone}/${rep.visitsTotal} ${l10n.visits} · '
              '${l10n.empSafe} ${Money.format(rep.safeBalance)} · '
              '${l10n.empInventory} ${AppFormat.qty(rep.inventoryQty)}',
              style: TextStyle(
                color: isDark
                    ? scheme.onSurfaceVariant
                    : AppColors.onSurfaceVariant,
              ),
            ),
            if (rep.hasSupervisorItinerary) ...[
              const SizedBox(height: 4),
              GestureDetector(
                onTap: onItineraryTap,
                child: ManagerStatusChip(
                  label: l10n.itineraryBuiltFor(rep.journeyStopCount),
                  tone: ManagerChipTone.info,
                  icon: Icons.route,
                ),
              ),
            ],
          ],
        ),
        trailing: Text(
          '${rep.coveragePct.toStringAsFixed(0)}%',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.secondary,
          ),
        ),
      ),
    );
  }
}
