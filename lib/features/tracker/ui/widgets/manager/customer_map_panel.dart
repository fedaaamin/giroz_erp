import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/customer_map_markers.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_map_tile_layer.dart';
import 'package:latlong2/latlong.dart';

/// Small embedded map of customers with an expand-to-fullscreen button.
class CustomerMapPanel extends StatelessWidget {
  const CustomerMapPanel({
    super.key,
    required this.mapController,
    required this.center,
    required this.customers,
    required this.selectedIds,
    required this.onMapTap,
    required this.onCustomerTap,
    required this.onExpand,
    this.pin,
  });

  final MapController mapController;
  final LatLng center;
  final List<Customer> customers;
  final Set<String> selectedIds;
  final LatLng? pin;
  final ValueChanged<LatLng> onMapTap;
  final ValueChanged<Customer> onCustomerTap;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 220,
        child: Stack(
          children: [
            FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: center,
                initialZoom: 14,
                onTap: (_, point) => onMapTap(point),
              ),
              children: [
                const ManagerMapTileLayer(),
                MarkerLayer(
                  markers: buildCustomerMarkers(
                    customers: customers,
                    selectedIds: selectedIds,
                    isAr: l10n.isAr,
                    topOutstandingLabel: l10n.topOutstanding,
                    onTap: onCustomerTap,
                  ),
                ),
                if (pin != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: pin!,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_on,
                          color: TrackerColors.danger,
                          size: 36,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            PositionedDirectional(
              top: 8,
              end: 8,
              child: Material(
                color: TrackerColors.card,
                elevation: 2,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: l10n.expandMap,
                  onPressed: onExpand,
                  icon: const Icon(Icons.fullscreen),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
