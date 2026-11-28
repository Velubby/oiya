import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

import '../models/place.dart';

class PlaceController extends StateNotifier<List<Place>> {
  PlaceController(this._box) : super(const []) {
    _load();
  }

  final Box<Map> _box;

  void _load() {
    final items = <Place>[];
    for (final key in _box.keys) {
      final raw = _box.get(key);
      if (raw == null) continue;
      try {
        items.add(Place.fromMap(raw));
      } catch (_) {}
    }
    items.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    state = items;
  }

  Future<void> add(Place place) async {
    final next = [...state, place]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    state = next;
    await _box.put(place.id, place.toMap());
  }
}
