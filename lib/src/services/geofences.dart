import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:native_geofence/native_geofence.dart';

import '../models/oiya.dart';
import 'notifications.dart';
import 'sidecar.dart';

/// Registers Near triggers with the OS geofencing API.
class Geofences {
  Geofences._();

  static bool _ready = false;

  static Future<void> init() async {
    if (_ready) return;
    try {
      await NativeGeofenceManager.instance.initialize();
      _ready = true;
    } catch (error) {
      debugPrint('geofence init: $error');
    }
  }

  static Future<bool> register(Oiya oiya) async {
    final near = oiya.nearTrigger;
    if (near == null || !oiya.isActive) return false;
    final permission = await Geolocator.checkPermission();
    if (permission != LocationPermission.always) return false;

    await Sidecar.write(oiya);
    await init();
    if (!_ready) return false;

    final left = oiya.expiresAt?.difference(DateTime.now());
    try {
      await NativeGeofenceManager.instance.createGeofence(
        Geofence(
          id: oiya.id,
          location: Location(latitude: near.lat, longitude: near.lng),
          radiusMeters: near.radiusM,
          triggers: const {GeofenceEvent.enter},
          iosSettings: const IosGeofenceSettings(initialTrigger: false),
          androidSettings: AndroidGeofenceSettings(
            initialTriggers: const <GeofenceEvent>{},
            expiration: left == null || left.isNegative ? null : left,
            notificationResponsiveness: const Duration(minutes: 1),
          ),
        ),
        geofenceTriggered,
      );
      return true;
    } catch (error) {
      debugPrint('geofence ${oiya.id}: $error');
      return false;
    }
  }

  static Future<void> remove(String oiyaId) async {
    try {
      await init();
      if (_ready) {
        await NativeGeofenceManager.instance.removeGeofenceById(oiyaId);
      }
    } catch (_) {}
    await Sidecar.remove(oiyaId);
  }
}

@pragma('vm:entry-point')
Future<void> geofenceTriggered(GeofenceCallbackParams params) async {
  if (params.event != GeofenceEvent.enter) return;
  for (final fence in params.geofences) {
    final doc = await Sidecar.read(fence.id);
    if (doc == null) continue;
    await Notifications.show(
      oiyaId: fence.id,
      title: doc['title'] as String? ?? 'oiya',
      body: doc['body'] as String? ?? 'you are near.',
      photoPath: doc['photoPath'] as String?,
    );
  }
}
