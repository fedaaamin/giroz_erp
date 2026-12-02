import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Default map position (Cairo) used when nothing else is known.
const LatLng managerMapDefaultCenter = LatLng(30.08, 31.33);

/// OpenStreetMap tiles shared by every manager map.
class ManagerMapTileLayer extends StatelessWidget {
  const ManagerMapTileLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'com.giroz.erp',
    );
  }
}
