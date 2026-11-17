import 'dart:async';

import 'package:geolocator/geolocator.dart';

class GeofenceStatusResult {
  const GeofenceStatusResult({required this.within, required this.label});

  final bool? within;
  final String label;
}

/// Fresh last-known first, then low-accuracy, then medium.
class AttendanceLocationResolver {
  const AttendanceLocationResolver();

  Future<Position?> resolve({bool required = false}) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (required) await openSettingsIfNeeded(openAppSettings: false);
      return null;
    }

    final permission = await ensurePermission();
    if (permission == LocationPermission.denied) {
      return null;
    }
    if (permission == LocationPermission.deniedForever) {
      if (required) await openSettingsIfNeeded(openAppSettings: true);
      return null;
    }

    final recent = await recentLastKnownPosition();
    if (recent != null) return recent;

    final lowAccuracy = await currentPosition(
      accuracy: LocationAccuracy.low,
      timeout: const Duration(seconds: 8),
    );
    if (lowAccuracy != null) return lowAccuracy;

    final mediumAccuracy = await currentPosition(
      accuracy: LocationAccuracy.medium,
      timeout: const Duration(seconds: 12),
    );
    if (mediumAccuracy != null) return mediumAccuracy;

    return recentLastKnownPosition(ignoreAge: true);
  }

  Future<LocationPermission> ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission;
  }

  Future<void> openSettingsIfNeeded({required bool openAppSettings}) async {
    try {
      if (openAppSettings) {
        await Geolocator.openAppSettings();
      } else {
        await Geolocator.openLocationSettings();
      }
    } on Exception {
      // Settings screen may be unavailable on some devices.
    }
  }

  Future<Position?> recentLastKnownPosition({bool ignoreAge = false}) async {
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) return null;
      if (ignoreAge) return last;
      final age = DateTime.now().difference(last.timestamp);
      if (!age.isNegative && age <= const Duration(minutes: 5)) {
        return last;
      }
      return null;
    } on TimeoutException {
      return null;
    } on Exception {
      return null;
    }
  }

  Future<Position?> currentPosition({
    required LocationAccuracy accuracy,
    required Duration timeout,
  }) async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: accuracy,
          timeLimit: timeout,
        ),
      );
    } on TimeoutException {
      return null;
    } on Exception {
      return null;
    }
  }
}
