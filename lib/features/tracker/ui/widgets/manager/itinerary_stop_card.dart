import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/itinerary_stop_draft.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/itinerary_stop_checklist.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/itinerary_stop_header.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';

/// One stop of the itinerary: customer info, reorder/remove, and its tasks.
class ItineraryStopCard extends StatelessWidget {
  const ItineraryStopCard({
    super.key,
    required this.position,
    required this.stopCount,
    required this.stop,
    required this.customer,
    required this.isTopDebt,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
    required this.onAddChecklistItem,
    required this.onRemoveChecklistItem,
  });

  /// Zero-based position in the route.
  final int position;
  final int stopCount;
  final ItineraryStopDraft stop;
  final Customer? customer;
  final bool isTopDebt;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onRemove;
  final VoidCallback onAddChecklistItem;
  final ValueChanged<int> onRemoveChecklistItem;

  @override
  Widget build(BuildContext context) {
    return ManagerCard(
      color: isTopDebt ? TrackerColors.dangerSoft : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ItineraryStopHeader(
            position: position,
            stopCount: stopCount,
            customerId: stop.customerId,
            customer: customer,
            isTopDebt: isTopDebt,
            onMoveUp: onMoveUp,
            onMoveDown: onMoveDown,
            onRemove: onRemove,
          ),
          const Divider(height: 20),
          ItineraryStopChecklist(
            items: stop.checklist,
            onAdd: onAddChecklistItem,
            onRemove: onRemoveChecklistItem,
          ),
        ],
      ),
    );
  }
}
