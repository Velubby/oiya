import 'package:flutter/material.dart';

import '../services/location.dart';
import '../services/notifications.dart';

/// Explains and requests background location for Near triggers.
Future<bool> ensureNearPermission(BuildContext context) async {
  await Notifications.requestPermission();
  if (await LocationService.hasBackground()) return true;
  if (!context.mounted) return false;

  final allow = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('near alerts'),
      content: const Text(
        "to tap you when you're back, oiya needs location 'all the time'. "
        'time reminders still work without it.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('not now')),
        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('allow')),
      ],
    ),
  );
  if (allow != true) return false;

  if (await LocationService.ensureBackground()) return true;
  if (!context.mounted) return false;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: const Text("choose 'allow all the time' in settings."),
      action: SnackBarAction(label: 'settings', onPressed: LocationService.openSettings),
    ),
  );
  return false;
}
