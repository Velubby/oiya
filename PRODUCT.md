# oiya

## One line

Catch a thought, a photo, or a place now. Get it back at the right time or place.

## Product

oiya is a private, offline memory tool for Android. It exists for the moment you
remember something you forgot: where the car is, what to buy, where the passport
is. Capture is fast and structure is optional. Return happens by clock time or by
walking near a place.

## Audience

The author first: a student who forgets small practical things and wants a tool
that opens, catches, and gets out of the way. Secondary: anyone who parks in large
lots, stores things in different places, or forgets errands.

## Jobs

1. Catch a note, photo, or parking spot in two taps.
2. Find the car by distance and system navigation.
3. Get nudged at a chosen time or within 200 m of a place.
4. Clear an item with one swipe. Undo if it was a mistake.

## Non-goals

Journaling, habits, streaks, social features, cloud sync, accounts, analytics,
custom maps, address search, iOS, web, desktop.

## Surface

One home screen: a short intro, capture, then open items. A read-only detail
screen with a Find section for items with GPS. Bottom sheets for near/place
choices. No tabs. No edit sheet in v1; recapture to change something.

## Visual direction

Pure monochrome. `#FAFAFA` canvas and `#111` ink, inverted for dark mode. System
sans for content, monospace uppercase labels, tight display type, square corners,
1px rules only where structure needs them. No shadows, gradients, ambient
hairlines, or decorative noise. Photos are the only color on screen. Portfolio
rhythm: wordmark, label, large statement, quiet list.

## Voice

Simple, catchy, human. Lowercase brand. Short sentences. No productivity jargon,
no "second brain", no "external memory", no "catch the oiya moment".

Examples:

- `Remember this.`
- `What shouldn't you forget?`
- `Nothing on your mind.`
- `oiya!`
- `You're close.`

## Constraints

- Android only, minSdk 24.
- Under about 2,000 lines of Dart; files under about 200 lines.
- One tokens file. Tests excluded from the line budget.
- Offline. No network calls.

## Assumptions

- The PRD and the 28 Nov 2026 decisions are the source of truth.
- The app follows the system light/dark setting; no in-app theme control.
- Notifications use inexact alarms, so a time trigger may fire a little late.
- Near triggers need background location; if declined, time triggers and Find
  still work.
