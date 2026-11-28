import 'package:flutter_test/flutter_test.dart';
import 'package:oiya/src/models/oiya.dart';
import 'package:oiya/src/models/trigger.dart';

void main() {
  group('Oiya', () {
    final createdAt = DateTime(2026, 11, 28, 14, 30);

    test('uses the note as the title', () {
      final oiya = Oiya(id: 'a', note: '  buy cooking oil  ', createdAt: createdAt);
      expect(oiya.title, 'buy cooking oil');
    });

    test('falls back to level, expiry, near, photo, then oiya', () {
      expect(Oiya(id: 'a', level: 'L2', createdAt: createdAt).title, 'parked · L2');
      expect(
        Oiya(id: 'a', createdAt: createdAt, expiresAt: createdAt.add(const Duration(hours: 1))).title,
        'parked here',
      );
      expect(
        Oiya(
          id: 'a',
          createdAt: createdAt,
          triggers: const [NearTrigger(lat: 1, lng: 2, label: 'home')],
        ).title,
        'near home',
      );
      expect(Oiya(id: 'a', photoPath: 'photo.jpg', createdAt: createdAt).title, 'photo');
      expect(Oiya(id: 'a', createdAt: createdAt).title, 'oiya');
    });

    test('round trips through a map', () {
      final oiya = Oiya(
        id: 'a',
        note: 'passport',
        level: 'drawer',
        photoPath: 'photo.jpg',
        lat: 1.5,
        lng: 2.5,
        accuracyM: 12,
        createdAt: createdAt,
        expiresAt: createdAt.add(const Duration(hours: 24)),
        triggers: [
          TimeTrigger(createdAt.add(const Duration(hours: 2))),
          const NearTrigger(lat: 1, lng: 2, label: 'home'),
        ],
      );

      final copy = Oiya.fromMap(oiya.toMap());
      expect(copy.id, oiya.id);
      expect(copy.note, oiya.note);
      expect(copy.level, oiya.level);
      expect(copy.photoPath, oiya.photoPath);
      expect(copy.lat, oiya.lat);
      expect(copy.lng, oiya.lng);
      expect(copy.accuracyM, oiya.accuracyM);
      expect(copy.createdAt, oiya.createdAt);
      expect(copy.expiresAt, oiya.expiresAt);
      expect(copy.triggers, hasLength(2));
      expect(copy.timeTrigger!.at, createdAt.add(const Duration(hours: 2)));
      expect(copy.nearTrigger!.label, 'home');
    });

    test('done, undo, and expiry', () {
      final expired = Oiya(id: 'a', createdAt: createdAt, expiresAt: createdAt.subtract(const Duration(minutes: 1)));
      expect(expired.isExpired, isTrue);
      expect(expired.isActive, isFalse);

      final oiya = Oiya(id: 'a', createdAt: createdAt);
      expect(oiya.isActive, isTrue);
      expect(oiya.done().isDone, isTrue);
      expect(oiya.done().isActive, isFalse);
      expect(oiya.done().undone().isActive, isTrue);
    });

    test('extend adds 24 hours from now', () {
      final oiya = Oiya(id: 'a', createdAt: createdAt);
      final longer = oiya.extended();
      expect(longer.expiresAt!.difference(DateTime.now()).inHours, inInclusiveRange(23, 24));
    });
  });
}
