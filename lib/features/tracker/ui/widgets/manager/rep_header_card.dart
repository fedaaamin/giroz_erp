import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/manager_display_helpers.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';

/// Rep name, live status and the customer they are visiting now.
class RepHeaderCard extends StatelessWidget {
  const RepHeaderCard({super.key, required this.rep, this.position});

  final RepDayStats rep;
  final RepPosition? position;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final status = position?.status ?? rep.status;
    final currentCustomer = position?.customerName ?? rep.currentCustomer;
    return ManagerCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: TrackerColors.primarySoft,
            child: Icon(Icons.person, color: TrackerColors.primary, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rep.label(l10n.isAr),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  repStatusLabel(l10n, status),
                  style: TextStyle(color: TrackerColors.textMuted),
                ),
                if (currentCustomer != null)
                  Text(
                    '${l10n.nowAt}: $currentCustomer',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: TrackerColors.primary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
