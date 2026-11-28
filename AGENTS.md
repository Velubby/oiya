# oiya

Catch a thought, a photo, or a place now. Get it back at the right time or place.

## Product

- Android-only, offline, private. No accounts, analytics, or network calls.
- One item type: `Oiya`. Optional fields only.
- Two jobs: catch something fast, return it by time or place.
- No journal, habits, streaks, archive, gamification, or editing in v1.
- Done and expired items hide immediately. Purge them after 24 hours.
- `still here` extends a parking pin by 24 hours.
- All user-visible brand text is lowercase `oiya`. Code identifiers stay PascalCase.

## Stack

- Flutter, Riverpod 2, Hive CE.
- Two Hive boxes: `oiyas`, `places`. Store plain maps.
- `native_geofence` for Near triggers. `flutter_local_notifications` for Time triggers.
- `geolocator` for position and permissions. The system camera via a native capture intent.
- Photos live in app documents, compressed, referenced by path.
- Geofence callbacks run in a headless engine. Use the JSON sidecar in
  `oiya_geofences/`; never open Hive there.

## Rules

- No new dependency without asking.
- Delete code instead of commenting it out.
- Plan first. Surface assumptions. Keep changes surgical.
- One folder per feature. Keep files under about 200 lines.
- Keep the whole app under about 2,000 lines of Dart. Tests are excluded.
- All colors, spacing, and type come from `lib/src/theme/tokens.dart`.
- Run `flutter analyze` and `flutter test` after changes.
- Default app icon and splash. Debug signing for now.

## Commands

```sh
flutter analyze
flutter test
flutter run
```
