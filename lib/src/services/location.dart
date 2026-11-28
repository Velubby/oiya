import 'dart:async';

import 'package:geolocator/geolocator.dart';

class LocationFailure implements Exception {
  const LocationFailure(this.message);

  final String message;
}

/// Position and the foreground/background permission flow.
class LocationService {
  LocationService._();

  static Future<Position?> current({bool request = true}) async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && request) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return null;
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)),
      );
    } on TimeoutException {
      throw const LocationFailure('location timed out. try again.');
    } catch (_) {
      throw const LocationFailure('could not get location.');
    }
  }

  /// Reads the position only when permission was already granted.
  static Future<Position?> peek() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return null;
    }
    return current(request: false);
  }

  static Future<bool> hasBackground() async => await Geolocator.checkPermission() == LocationPermission.always;

  static Future<bool> ensureBackground() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.whileInUse) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always;
  }

  static Future<void> openSettings() => Geolocator.openAppSettings();
}
