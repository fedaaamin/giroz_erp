import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';

/// Tappable banner shown when the rep already has an itinerary.
class RepItineraryBanner extends StatelessWidget {
  const RepItineraryBanner({
    super.key,
    required this.stopCount,
    required this.builtBy,
    required this.onTap,
  });

  final int stopCount;
  final String builtBy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return ManagerCard(
      color: TrackerColors.primarySoft,
      onTap: onTap,
      child: Row(
        children: [
          Icon(Icons.route, color: TrackerColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.itineraryBuiltFor(stopCount),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: TrackerColors.primary,
                  ),
                ),
                if (builtBy.isNotEmpty)
                  Text(
                    builtBy,
                    style: TextStyle(
                      fontSize: 12,
                      color: TrackerColors.textMuted,
                    ),
                  ),
                Text(
                  l10n.openEditItinerary,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.edit_outlined, color: TrackerColors.primary),
        ],
      ),
    );
  }
}
