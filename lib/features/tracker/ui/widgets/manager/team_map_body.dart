import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/manager_display_helpers.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_map_label_pin.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_map_tile_layer.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/team_roster_sheet.dart';
import 'package:latlong2/latlong.dart';

/// Map with one marker per rep plus the roster sheet.
class TeamMapBody extends StatelessWidget {
  const TeamMapBody({
    super.key,
    required this.positions,
    required this.onRepTap,
  });

  final List<RepPosition> positions;
  final ValueChanged<String> onRepTap;

  @override
  Widget build(BuildContext context) {
    final isAr = TrackerL10n.of(context).isAr;
    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: _initialCenter(),
            initialZoom: 12.4,
          ),
          children: [
            const ManagerMapTileLayer(),
            MarkerLayer(markers: _markers(isAr)),
          ],
        ),
        TeamRosterSheet(positions: positions, onRepTap: onRepTap),
      ],
    );
  }

  LatLng _initialCenter() {
    if (positions.isEmpty) return managerMapDefaultCenter;
    return LatLng(positions.first.lat, positions.first.lng);
  }

  List<Marker> _markers(bool isAr) {
    return [
      for (final position in positions)
        Marker(
          point: LatLng(position.lat, position.lng),
          width: 160,
          height: 64,
          child: ManagerMapLabelPin(
            label: isAr ? position.name : position.nameEn,
            icon: Icons.location_on,
            iconColor: repStatusColor(position.status),
            onTap: () => onRepTap(position.userId),
          ),
        ),
    ];
  }
}
