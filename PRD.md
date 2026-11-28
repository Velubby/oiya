# oiya: Product Requirements Document

Draft v0.2 · 28 November 2026 · Android-first personal project · Rework of the existing Flutter app

## 1. Overview

oiya is a minimalist memory tool for the moment you remember something you forgot. The name comes from the reflex word "oiya!" (Indonesian for "oh right!"). The app does two jobs: **catch** a thought, photo, or place in two taps, and **return** it at the moment it matters, such as when you walk back toward your parked car.

One-line purpose: *Catch a thought, photo, or place. Return it by time or place.*

## 2. Problem

People forget two kinds of things: things they meant to do (buy cooking oil) and things they needed to remember about the physical world (where the car is parked in a mall). Existing notes and reminder apps are slow to open, ask for too much structure, and only remind by clock time. The context that actually matters (place, situation, event) is ignored.

The current oiya app drifted toward a journal with streaks, a fake Polaroid camera, exam scheduling, and 7/14/30-day resurfacing. Those features serve learning and habit-building, not remembering.

## 3. Goals and Non-goals

**Goals**

- Capture an item in two taps or fewer, from outside the app where possible.
- Return items using context triggers (place, time, event), not only the clock.
- Work fully offline. Photos, notes, and locations never leave the device.
- Keep the codebase small enough to understand in one sitting.

**Non-goals (v1)**

- Journaling, long notes, or an archive of past memories.
- Streaks, gamification, or habit tracking.
- iOS, web, or desktop targets.
- Cloud sync, accounts, or sharing.
- Custom map UI or address search.

## 4. Target User

Primary user is the author: a student who often forgets small practical things and wants a fast, private, low-friction tool. Secondary users are anyone who parks in large lots, stores things in different places, or forgets errands.

## 5. Core Concept: the oiya

Everything in the app is one item type, an **oiya**. All fields are optional, so one model covers every use case.

| Use case | Note | Photo | GPS | Trigger | Expiry |
| --- | --- | --- | --- | --- | --- |
| "I parked here" | level / zone | yes | yes | Near | 24 h |
| "Buy cooking oil" | text | no | no | Time or Near a saved place | none |
| "Passport is in this drawer" | text | yes | no | none | none |

## 6. User Stories

1. As a driver, I tap one button after parking and the app saves a photo, my GPS position, and the time, so I can find the car later.
2. As a shopper, I get a notification with the photo when I walk back near the parking spot.
3. As a busy person, I capture a text oiya from a home-screen widget without opening the app.
4. As a user, I attach a time or place trigger to an oiya only when I want one, so capture stays fast.
5. As a user, I clear an oiya with one swipe and expired parking pins disappear on their own.
6. As a privacy-minded user, I know nothing leaves my phone.

## 7. Functional Requirements

### 7.1 MVP (v1)

- **FR-1 Quick capture.** One screen with a text field and a camera button. Saving takes at most two taps.
- **FR-2 Parking pin preset.** One action that opens the camera, records GPS with accuracy, optional level/zone field, adds a Near trigger and a 24-hour expiry.
- **FR-3 Open items list.** Shows active oiyas with photo thumbnail, note, and age. Swipe to mark done.
- **FR-4 Find mode.** For items with GPS: distance and a Navigate button that opens the system maps app through a `geo:` link.
- **FR-5 Time trigger.** Schedule a local notification at a chosen time.
- **FR-6 Near trigger.** Notify when the user enters a 150 to 200 m radius around a saved or pinned location, using the OS geofencing API.
- **FR-7 Auto-expiry.** Items with an expiry are removed after it passes.
- **FR-8 Rough-location warning.** If GPS accuracy is poor (for example indoors), show a notice and encourage taking a photo of a pillar or level sign.
- **FR-9 Saved places.** Name the current location (Home, Campus) and reuse it for Near triggers.

### 7.2 v1.1

- Home-screen widget and Quick Settings tile for capture.
- Share-target so text or images shared from other apps become oiyas.
- **Auto-pin on Bluetooth disconnect from the car.** The app saves GPS when the phone disconnects from the car and prompts "Add a photo?".

### 7.3 Later

- Leave trigger (notify when leaving a place with an unfinished item).
- Barometer-based floor hint ("about two floors above your car").
- Other event triggers: home Wi-Fi connect, charger plugged in, headphones connected.
- Local encrypted export/import backup.
- Voice capture.

## 8. Trigger Model

A trigger is a small rule attached to an oiya. An oiya can have zero or more.

```
Trigger = Time(at) | Near(lat, lng, radius) | Leave(placeId) | Event(kind)
```

One evaluator receives a fired trigger, finds the owning oiya, and shows the notification. Adding a new trigger type means adding one class, not changing the model.

## 9. UX Principles

- **Two taps to capture.** Triggers are optional chips (`+ Time`, `+ Near here`) and default to none.
- **One screen of content.** Capture on top, open items below. No tabs unless forced.
- **Minimalist visuals.** Pure monochrome, no shadows, one type scale, tokens defined in a single file, system light/dark.
- **Personality in microcopy.** The capture button reads "Oiya!" and notifications sound like the user's own brain nudging them.
- **Photos are for recognition.** Store compressed images locally; resolution only needs to be good enough to recognize a spot.

## 10. Data Model

```
Oiya   { id, note?, level?, photoPath?, lat?, lng?, accuracyM?,
         createdAt, expiresAt?, doneAt?, triggers[] }
Place  { id, name, lat, lng, radiusM }
```

Storage: two local Hive CE boxes (`oiyas`, `places`). Photos live in app storage, referenced by path.

## 11. Technical Approach

- **Framework:** Flutter, Android only. Remove `ios/`, `web/`, and `windows/`.
- **State:** Riverpod controllers talk directly to local storage. No repository layer.
- **Storage:** Hive CE `2.24.0`, boxes `oiyas` and `places`, plain maps, no adapters.
- **Near triggers:** `native_geofence` `1.5.1` (minSdk 24). It re-registers after reboot and app update. The headless callback reads a per-geofence JSON sidecar, never Hive.
- **Time triggers:** `flutter_local_notifications` `22.3.3` with `AndroidScheduleMode.inexactAllowWhileIdle`, so no exact-alarm permission.
- **Photos:** `image_picker` system camera, compressed to about 1600 px and quality 72.
- **Location:** `geolocator` for position and the foreground/background permission flow. If Android 11+ grants only while-in-use, point the user to app settings for "allow all the time".
- **Find:** distance and a `geo:` link through `url_launcher`. No compass in v1.

## 12. Permissions and Platform Constraints

- Camera and foreground location for the MVP pin flow.
- Near triggers need background location, a separate second prompt on Android 10+. Show an explanation screen first; time-based oiyas must still work if it is declined.
- Notification permission is a runtime prompt on Android 13+. Exact alarms need extra handling on newer versions.
- Bluetooth events need `BLUETOOTH_CONNECT` on Android 12+.
- Geofences can be dropped after reboot or app update, so re-register on boot and on app start.
- Geofence limits: roughly 100 fences per app, and radii under about 100 to 150 m are unreliable.
- Aggressive vendor ROMs (Xiaomi, Oppo, Vivo) may kill background work. Provide a settings tip for battery optimization.
- Geofencing depends on Google Play Services. Devices without it are out of scope.

## 13. Privacy and Security

- All data stays on the device. No accounts, analytics, or network calls in v1.
- Location is collected only to create oiyas and evaluate triggers.
- Deleting an oiya deletes its photo file.
- Future backup export must be encrypted.

## 14. Success Metrics

This is a personal project, so metrics are practical:

- Capture to saved in under 5 seconds for a text oiya and under 10 seconds for a parking pin.
- Near notification fires correctly in at least 8 of 10 real parking tests.
- Zero feature usage the author does not actually need after a month of daily use.
- Codebase stays under about 2,000 lines of Dart, plus a small Kotlin module.

## 15. Risks and Mitigations

| Risk | Mitigation |
| --- | --- |
| Poor indoor GPS | Mandatory-feeling photo, level/zone field, accuracy warning |
| Background location denied | Time triggers and manual Find mode still work |
| Vendor ROM kills background work | In-app guidance, test on a real device early |
| Geofence dropped after reboot | Re-register on boot and app start |
| Scope creep back to a journal | Purpose line in `AGENTS.md`; cut anything that does not serve catch or return |
| Storage library maintenance | Hive CE, plain maps, no adapters |

## 16. Milestones

1. **Simplify.** Remove Polaroid camera, exam mode, theme controller, 14-day grid, streaks, and non-Android targets. Write `AGENTS.md`.
2. **Core model.** Oiya model, quick capture, open items list, swipe to done.
3. **Pin flow.** Camera, GPS with accuracy, level/zone, parking preset, auto-expiry, Find mode with distance and Navigate.
4. **Triggers.** Time trigger, saved places, Near trigger via geofencing, boot re-registration, permission flow.
5. **Capture shortcuts.** Widget, Quick Settings tile, share-target.
6. **Auto-pin.** Bluetooth disconnect detection, then optional barometer floor hint.

## 17. Working Style (for opencode)

Add these to `AGENTS.md` so the agent follows them every session:

- Purpose line at the top: catch a thought, photo, or place; return it by time or place.
- Plan mode first; propose deletions and structure before editing.
- One change per commit; run `flutter analyze` after each.
- No new dependency without asking. Delete code rather than commenting it out.
- One folder per feature, no file over about 200 lines, comments only where code cannot explain itself.
- All colors, spacing, and type come from a single tokens file.

## 18. Decisions (28 November 2026)

- **Storage:** Hive CE, two boxes, no adapters. Wipe the old `memories`, `reminders`, and `settings` boxes; no migration.
- **Near triggers:** `native_geofence`; the callback uses a JSON sidecar because Hive cannot be opened in the headless engine.
- **Time triggers:** `flutter_local_notifications` with inexact alarms. Time triggers still work if background location is declined.
- **Parking preset:** system camera, GPS with accuracy, optional level, Near trigger at 200 m, 24-hour expiry. If background location is declined, save the pin without the geofence and keep Find working.
- **Find:** distance and Navigate only. No compass in v1.
- **Done and expiry:** hide immediately, SnackBar Undo, purge after 24 hours. `still here` adds 24 hours.
- **Editing:** no edit sheet in v1. Detail is read-only. Recapture to change something.
- **Visual:** pure monochrome, portfolio-inspired, system light/dark, one tokens file. No in-app theme control.
- **Platform:** Android only, app ID `dev.velubby.oiya`, minSdk 24, default icon and splash, debug signing for now.
- **Deferred:** Bluetooth auto-pin, widget, Quick Settings tile, share target, compass, voice, backup.
