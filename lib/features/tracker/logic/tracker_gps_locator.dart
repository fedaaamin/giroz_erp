import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

/// Reads the device GPS. Falls back to a fixed point when GPS is unavailable.
class TrackerGpsLocator {
  const TrackerGpsLocator();

  static const double _fallbackLat = 30.0669;
  static const double _fallbackLng = 31.3315;

  Future<GpsFix> currentFix() async {
    try {
      final serviceEnabled = await _ensureLocationService();
      final permission = await _ensurePermission();
      if (!serviceEnabled || !_isGranted(permission)) {
        return _fallbackFix(accuracyMeters: 18, locationEnabled: false);
      }
      return await _readPosition();
    } catch (error) {
      debugPrint('Tracker GPS read failed: $error');
      return _fallbackFix(accuracyMeters: 22, locationEnabled: true);
    }
  }

  Future<GpsFix> _readPosition() async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return GpsFix(
      lat: position.latitude,
      lng: position.longitude,
      accuracyM: position.accuracy,
      mock: position.isMocked,
      locationEnabled: true,
    );
  }

  Future<bool> _ensureLocationService() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (enabled) return true;
    await Geolocator.openLocationSettings();
    return Geolocator.isLocationServiceEnabled();
  }

  Future<LocationPermission> _ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      permission = await Geolocator.checkPermission();
    }
    return permission;
  }

  bool _isGranted(LocationPermission permission) {
    return permission != LocationPermission.denied &&
        permission != LocationPermission.deniedForever;
  }

  GpsFix _fallbackFix({
    required double accuracyMeters,
    required bool locationEnabled,
  }) {
    return GpsFix(
      lat: _fallbackLat,
      lng: _fallbackLng,
      accuracyM: accuracyMeters,
      mock: false,
      locationEnabled: locationEnabled,
    );
  }
}
