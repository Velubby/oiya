import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/oiya.dart';

/// Local notifications for time triggers and geofence callbacks.
class Notifications {
  Notifications._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static final taps = StreamController<String>.broadcast();
  static String? launchPayload;
  static bool _ready = false;

  static Future<void> init() async {
    await _ensurePlugin();
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (error) {
      debugPrint('timezone: $error');
    }
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) launchPayload = launch!.notificationResponse?.payload;
  }

  static Future<void> _ensurePlugin({bool headless = false}) async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveNotificationResponse: headless
          ? null
          : (response) {
              final payload = response.payload;
              if (payload != null && payload.isNotEmpty) taps.add(payload);
            },
    );
    _ready = true;
  }

  static int idFor(String oiyaId) => oiyaId.codeUnits.fold(17, (hash, unit) => (hash * 31 + unit) & 0x7fffffff);

  static Future<void> schedule(Oiya oiya) async {
    final at = oiya.timeTrigger?.at;
    if (at == null) return;
    await _ensurePlugin();
    await _plugin.zonedSchedule(
      id: idFor(oiya.id),
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: _details(oiya: oiya),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: oiya.title,
      body: 'come back to this.',
      payload: oiya.id,
    );
  }

  static Future<void> requestPermission() async {
    await _ensurePlugin();
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> cancel(String oiyaId) async {
    await _ensurePlugin();
    await _plugin.cancel(id: idFor(oiyaId));
  }

  static Future<void> show({
    required String oiyaId,
    required String title,
    required String body,
    String? photoPath,
  }) async {
    await _ensurePlugin(headless: true);
    await _plugin.show(
      id: idFor(oiyaId),
      title: title,
      body: body,
      notificationDetails: _details(photoPath: photoPath),
      payload: oiyaId,
    );
  }

  static NotificationDetails _details({Oiya? oiya, String? photoPath}) {
    final path = photoPath ?? oiya?.photoPath;
    final photo = path != null && File(path).existsSync() ? path : null;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'oiya',
        'oiya',
        channelDescription: 'the thing you asked to remember.',
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: photo == null
            ? null
            : BigPictureStyleInformation(FilePathAndroidBitmap(photo), contentTitle: oiya?.title),
      ),
    );
  }
}
