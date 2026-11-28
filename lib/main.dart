import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'src/app.dart';
import 'src/data/providers.dart';
import 'src/services/geofences.dart';
import 'src/services/notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // The old app stored journal and habit data. It is not oiya data.
  for (final name in const ['memories', 'reminders', 'settings']) {
    try {
      await Hive.deleteBoxFromDisk(name);
    } catch (error) {
      debugPrint('wipe $name: $error');
    }
  }

  final oiyas = await Hive.openBox<Map>('oiyas');
  final places = await Hive.openBox<Map>('places');

  try {
    await Notifications.init();
  } catch (error) {
    debugPrint('notifications: $error');
  }
  await Geofences.init();

  runApp(
    ProviderScope(
      overrides: [oiyaBoxProvider.overrideWithValue(oiyas), placeBoxProvider.overrideWithValue(places)],
      child: const OiyaApp(),
    ),
  );
}
