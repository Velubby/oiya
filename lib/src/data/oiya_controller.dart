import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

import '../models/oiya.dart';
import '../services/geofences.dart';
import '../services/notifications.dart';
import '../services/photos.dart';

class OiyaController extends StateNotifier<List<Oiya>> {
  OiyaController(this._box, {this.schedule = true}) : super(const []) {
    _load();
  }

  final Box<Map> _box;
  final bool schedule;
  final _ready = Completer<void>();
  Timer? _timer;

  /// Completes after the first read from disk.
  Future<void> get ready => _ready.future;

  Future<void> _load() async {
    final now = DateTime.now();
    final keep = <Oiya>[];
    final drop = <dynamic>[];
    final stale = <Oiya>[];
    for (final key in _box.keys) {
      final raw = _box.get(key);
      if (raw == null) continue;
      try {
        final oiya = Oiya.fromMap(raw);
        if (_old(oiya, now)) {
          drop.add(key);
          stale.add(oiya);
        } else {
          keep.add(oiya);
        }
      } catch (_) {
        drop.add(key);
      }
    }
    for (final key in drop) {
      await _box.delete(key);
    }
    for (final oiya in stale) {
      await _cancel(oiya);
      await Photos.delete(oiya.photoPath);
    }
    keep.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (!mounted) return;
    state = keep;
    _ready.complete();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _tick());
    if (schedule) {
      for (final oiya in keep.where((oiya) => oiya.isActive)) {
        await _schedule(oiya);
      }
    }
  }

  Future<void> add(Oiya oiya) async {
    await ready;
    state = [oiya, ...state];
    await _box.put(oiya.id, oiya.toMap());
    if (schedule) await _schedule(oiya);
  }

  Future<void> complete(String id) async {
    await ready;
    final oiya = _find(id);
    if (oiya == null) return;
    final done = oiya.done();
    _replace(done);
    await _box.put(id, done.toMap());
    if (schedule) await _cancel(done);
  }

  Future<void> restore(String id) async {
    await ready;
    final oiya = _find(id);
    if (oiya == null) return;
    final restored = oiya.undone();
    _replace(restored);
    await _box.put(id, restored.toMap());
    if (schedule) await _schedule(restored);
  }

  Future<void> extend(String id) async {
    await ready;
    final oiya = _find(id);
    if (oiya == null) return;
    final longer = oiya.extended();
    _replace(longer);
    await _box.put(id, longer.toMap());
    if (schedule) await _schedule(longer);
  }

  Future<void> _tick() async {
    final now = DateTime.now();
    final gone = state.where((oiya) => _old(oiya, now)).toList();
    for (final oiya in gone) {
      await _box.delete(oiya.id);
      await _cancel(oiya);
      await Photos.delete(oiya.photoPath);
    }
    if (!mounted) return;
    if (gone.isEmpty) {
      state = [...state];
    } else {
      state = state.where((oiya) => !gone.any((g) => g.id == oiya.id)).toList();
    }
  }

  bool _old(Oiya oiya, DateTime now) {
    final ended = oiya.doneAt ?? oiya.expiresAt;
    return ended != null && now.difference(ended) > const Duration(hours: 24);
  }

  Future<void> _schedule(Oiya oiya) async {
    if (!oiya.isActive) return;
    try {
      final time = oiya.timeTrigger;
      if (time != null && time.at.isAfter(DateTime.now())) {
        await Notifications.schedule(oiya);
      }
      if (oiya.nearTrigger != null) {
        await Geofences.register(oiya);
      }
    } catch (error) {
      debugPrint('schedule ${oiya.id}: $error');
    }
  }

  Future<void> _cancel(Oiya oiya) async {
    if (!schedule) return;
    try {
      await Notifications.cancel(oiya.id);
    } catch (_) {}
    await Geofences.remove(oiya.id);
  }

  Oiya? _find(String id) => state.where((oiya) => oiya.id == id).firstOrNull;

  void _replace(Oiya oiya) => state = [for (final other in state) other.id == oiya.id ? oiya : other];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
