# oiya

Catch a thought, a photo, or a place. Get it back at the right time or place.

oiya is a private, offline Android app for the moment you remember something you forgot. One item type, optional fields, two jobs: catch it fast and return it when it matters.

## What it does

- **Catch** a note, a photo, or both in one screen.
- **Return by time** with a local notification.
- **Return by place** with a native geofence around a saved place or your current spot.
- **Park** records the camera, GPS, optional level/zone, a Near trigger, and a 24-hour expiry in one action.
- **Find** shows distance and opens the system maps app. No compass in v1.
- **Done** hides an item immediately, with undo. Done and expired items are purged after 24 hours.
- **Still here** extends a parking pin by another 24 hours.

No accounts, analytics, network calls, journal, habits, streaks, or editing in v1. To change an item, catch it again.

## Stack

- Flutter, Riverpod 2, Hive CE.
- Two Hive boxes: `oiyas` and `places`, storing plain maps.
- `native_geofence` for Near triggers, with a JSON sidecar for the headless callback.
- `flutter_local_notifications` for Time triggers, using inexact alarms.
- `geolocator` for position and permissions.
- The system camera via a native capture intent.
- Photos are compressed into app documents and referenced by path.

## Structure

```
lib/
├── main.dart                    # Hive setup, box wipe, service init
└── src/
    ├── app.dart                 # MaterialApp, themes, notification taps
    ├── data/                    # Controllers and providers
    ├── models/                  # Oiya, Place, triggers
    ├── services/                # Geofences, notifications, photos, location
    ├── theme/tokens.dart        # All colors, spacing, and type
    ├── ui/                      # Home, capture, detail, Find, sheets
    └── util/                    # Formatting and geo links
```

All colors, spacing, and type come from `lib/src/theme/tokens.dart`. Keep files under about 200 lines and the app under about 2,000 nonblank Dart lines.

## Run

Requires Flutter with Dart 3.12+ and Android SDK 24+.

```sh
flutter pub get
flutter run
```

## Check

```sh
flutter analyze
flutter test
```

## Permissions

- Camera: only when you take a photo.
- Notifications: only when you add a Time trigger.
- Location: for parking and Near triggers. Background "allow all the time" is needed for geofences to fire while the app is closed.

Near triggers use the OS geofencing API and re-register after reboot. The headless callback reads `oiya_geofences/<id>.json` and never opens Hive.

## License

Proprietary. All rights reserved.
