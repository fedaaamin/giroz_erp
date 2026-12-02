import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_itinerary_state.dart';
import 'package:giroz_erp/features/tracker/logic/tracker_customer_catalog.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/itinerary_stop_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';

/// Ordered stop cards, or a hint card when there is nothing to show yet.
class ItineraryStopsSection extends StatelessWidget {
  const ItineraryStopsSection({
    super.key,
    required this.state,
    required this.customers,
    required this.onMove,
    required this.onRemove,
    required this.onAddChecklistItem,
    required this.onRemoveChecklistItem,
  });

  final TrackerItineraryState state;
  final List<Customer> customers;
  final void Function(int index, int delta) onMove;
  final ValueChanged<int> onRemove;
  final ValueChanged<int> onAddChecklistItem;
  final void Function(int stopIndex, int itemIndex) onRemoveChecklistItem;

  @override
  Widget build(BuildContext context) {
    if (state.loadingStops) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final hint = _hintText(TrackerL10n.of(context));
    if (hint != null) {
      return ManagerCard(
        child: Text(hint, style: TextStyle(color: TrackerColors.textMuted)),
      );
    }
    final topDebtId = TrackerCustomerCatalog.topDebtCustomerId([
      for (final stop in state.stops) ?_customerOf(stop.customerId),
    ]);
    return Column(
      children: [
        for (var index = 0; index < state.stops.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ItineraryStopCard(
              position: index,
              stopCount: state.stops.length,
              stop: state.stops[index],
              customer: _customerOf(state.stops[index].customerId),
              isTopDebt: state.stops[index].customerId == topDebtId,
              onMoveUp: () => onMove(index, -1),
              onMoveDown: () => onMove(index, 1),
              onRemove: () => onRemove(index),
              onAddChecklistItem: () => onAddChecklistItem(index),
              onRemoveChecklistItem: (itemIndex) =>
                  onRemoveChecklistItem(index, itemIndex),
            ),
          ),
      ],
    );
  }

  String? _hintText(TrackerL10n l10n) {
    if (state.userId == null) return l10n.pickSalesman;
    if (state.areaIds.isEmpty && state.stops.isEmpty)
      // ignore: curly_braces_in_flow_control_structures
      return l10n.pickAreasFirst;
    if (state.stops.isEmpty) return l10n.emptyItinerary;
    return null;
  }

  Customer? _customerOf(String customerId) {
    return customers.where((item) => item.id == customerId).firstOrNull;
  }
}
