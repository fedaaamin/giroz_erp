import 'package:geolocator/geolocator.dart';

class GeofenceStatusResult {
  const GeofenceStatusResult({required this.within, required this.label});

  final bool? within;
  final String label;
}

/// Fresh last-known first, then low-accuracy, then medium.
class EmployeeDashboardLocation {
  const EmployeeDashboardLocation();

  Future<Position?> resolve({bool required = false}) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (required) {
        try {
          await Geolocator.openLocationSettings();
        } catch (_) {}
      }
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return null;
    }
    if (permission == LocationPermission.deniedForever) {
      if (required) {
        try {
          await Geolocator.openAppSettings();
        } catch (_) {}
      }
      return null;
    }

    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        final age = DateTime.now().difference(last.timestamp);
        if (!age.isNegative && age <= const Duration(minutes: 5)) {
          return last;
        }
      }
    } catch (_) {}

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 8),
        ),
      );
    } catch (_) {}

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
    } catch (_) {}

    try {
      return await Geolocator.getLastKnownPosition();
    } catch (_) {
      return null;
    }
  }
}
