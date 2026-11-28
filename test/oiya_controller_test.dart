import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:oiya/src/data/oiya_controller.dart';
import 'package:oiya/src/models/oiya.dart';

void main() {
  late Directory dir;
  late Box<Map> box;
  late OiyaController controller;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('oiya_test_');
    Hive.init(dir.path);
  });

  setUp(() async {
    box = await Hive.openBox<Map>('oiyas');
    controller = OiyaController(box, schedule: false);
    await controller.ready;
  });

  tearDown(() async {
    controller.dispose();
    await box.close();
    await Hive.deleteBoxFromDisk('oiyas');
  });

  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('adds, completes, restores, and extends', () async {
    final oiya = Oiya(id: 'a', note: 'buy oil', createdAt: DateTime.now());
    await controller.add(oiya);
    expect(controller.state, hasLength(1));
    expect(controller.state.single.note, 'buy oil');
    expect(box.get('a'), isNotNull);

    await controller.complete('a');
    expect(controller.state.single.isDone, isTrue);

    await controller.restore('a');
    expect(controller.state.single.isDone, isFalse);

    await controller.extend('a');
    expect(controller.state.single.expiresAt, isNotNull);
  });

  test('loads saved items and drops stale ones', () async {
    controller.dispose();
    await box.close();
    await Hive.deleteBoxFromDisk('oiyas');
    box = await Hive.openBox<Map>('oiyas');

    final active = Oiya(id: 'active', createdAt: DateTime.now());
    final stale = Oiya(
      id: 'stale',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      expiresAt: DateTime.now().subtract(const Duration(days: 2)),
    );
    await box.put(active.id, active.toMap());
    await box.put(stale.id, stale.toMap());

    controller = OiyaController(box, schedule: false);
    await controller.ready;
    expect(controller.state.map((item) => item.id), ['active']);
    expect(box.get('stale'), isNull);
  });
}
