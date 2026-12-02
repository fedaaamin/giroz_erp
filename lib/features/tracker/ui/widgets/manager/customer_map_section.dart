import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/customer_map_panel.dart';
import 'package:latlong2/latlong.dart';

/// "Show map" switch and, when on, the customer map panel.
class CustomerMapSection extends StatelessWidget {
  const CustomerMapSection({
    super.key,
    required this.enabled,
    required this.onToggle,
    required this.mapController,
    required this.center,
    required this.customers,
    required this.selectedIds,
    required this.onMapTap,
    required this.onCustomerTap,
    required this.onExpand,
    this.pin,
  });

  final bool enabled;
  final ValueChanged<bool> onToggle;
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            l10n.mapOptional,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            l10n.tapMapHint,
            style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
          ),
          value: enabled,
          onChanged: onToggle,
        ),
        if (enabled) ...[
          const SizedBox(height: 8),
          CustomerMapPanel(
            mapController: mapController,
            center: center,
            customers: customers,
            selectedIds: selectedIds,
            pin: pin,
            onMapTap: onMapTap,
            onCustomerTap: onCustomerTap,
            onExpand: onExpand,
          ),
        ],
      ],
    );
  }
}
