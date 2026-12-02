import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/customer_map_markers.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_map_tile_layer.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';
import 'package:latlong2/latlong.dart';

/// Fullscreen customer map. Tap a marker to pop that [Customer].
class CustomerMapPickerPage extends StatelessWidget {
  const CustomerMapPickerPage({
    super.key,
    required this.customers,
    required this.selectedIds,
    required this.initialCenter,
  });

  final List<Customer> customers;
  final Set<String> selectedIds;
  final LatLng initialCenter;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return TrackerNestedScaffold(
      title: l10n.pickCustomerOnMap,
      actions: [
        IconButton(
          tooltip: l10n.expandMap,
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.fullscreen_exit),
        ),
      ],
      body: FlutterMap(
        options: MapOptions(initialCenter: initialCenter, initialZoom: 13),
        children: [
          const ManagerMapTileLayer(),
          MarkerLayer(
            markers: buildCustomerMarkers(
              customers: customers,
              selectedIds: selectedIds,
              isAr: l10n.isAr,
              topOutstandingLabel: l10n.topOutstanding,
              onTap: (customer) => Navigator.pop(context, customer),
            ),
          ),
        ],
      ),
    );
  }
}
