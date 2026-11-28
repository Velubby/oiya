import 'package:flutter_test/flutter_test.dart';
import 'package:oiya/src/models/oiya.dart';
import 'package:oiya/src/models/trigger.dart';
import 'package:oiya/src/util/format.dart';
import 'package:oiya/src/util/geo_uri.dart';

void main() {
  final now = DateTime(2026, 11, 28, 14, 30);

  test('age label', () {
    expect(ageLabel(now.subtract(const Duration(seconds: 20)), now: now), 'now');
    expect(ageLabel(now.subtract(const Duration(minutes: 5)), now: now), '5m');
    expect(ageLabel(now.subtract(const Duration(hours: 3)), now: now), '3h');
    expect(ageLabel(now.subtract(const Duration(days: 2)), now: now), '2d');
    expect(ageLabel(now.subtract(const Duration(days: 8)), now: now), '1w');
  });

  test('expiry label', () {
    expect(expiryLabel(now.add(const Duration(minutes: 30)), now: now), '30m');
    expect(expiryLabel(now.add(const Duration(hours: 5)), now: now), '5h');
    expect(expiryLabel(now.add(const Duration(days: 2)), now: now), '2d');
    expect(expiryLabel(now.subtract(const Duration(minutes: 1)), now: now), 'expired');
  });

  test('distance label', () {
    expect(distanceLabel(250), '250 m');
    expect(distanceLabel(1234), '1.2 km');
  });

  test('clock and time labels', () {
    expect(clockLabel(DateTime(2026, 11, 28, 9, 5)), '09:05');
    expect(timeLabel(DateTime(2026, 11, 28, 20), now: now), 'today 20:00');
    expect(timeLabel(DateTime(2026, 11, 29, 9), now: now), 'tomorrow 09:00');
    expect(timeLabel(DateTime(2026, 12, 1, 9), now: now), '1 dec 09:00');
  });

  test('trigger labels', () {
    final time = Oiya(id: 'a', createdAt: now, triggers: [TimeTrigger(DateTime(2026, 11, 29, 9))]);
    final near = Oiya(
      id: 'b',
      createdAt: now,
      triggers: const [NearTrigger(lat: 1, lng: 2, label: 'campus')],
    );
    expect(metaLabel(time, now: now), 'now · tomorrow 09:00');
    expect(triggerText(time.triggers.first), 'when · tomorrow 09:00');
    expect(metaLabel(near, now: now), 'now · near campus');
    expect(triggerText(near.triggers.first), 'near · campus');
  });

  test('distance between two points', () {
    final meters = distanceMeters(-6.2, 106.8, -6.2, 106.801);
    expect(meters, closeTo(111, 2));
  });

  test('geo uri', () {
    expect(geoUri(-6.2, 106.8).toString(), 'geo:-6.2,106.8?q=-6.2,106.8(oiya)');
  });
}
