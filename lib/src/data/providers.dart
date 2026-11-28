import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

import '../models/oiya.dart';
import '../models/place.dart';
import 'oiya_controller.dart';
import 'place_controller.dart';

final oiyaBoxProvider = Provider<Box<Map>>((ref) => throw UnimplementedError('oiyaBoxProvider must be overridden'));

final placeBoxProvider = Provider<Box<Map>>((ref) => throw UnimplementedError('placeBoxProvider must be overridden'));

final oiyaControllerProvider = StateNotifierProvider<OiyaController, List<Oiya>>(
  (ref) => OiyaController(ref.watch(oiyaBoxProvider)),
);

final placeControllerProvider = StateNotifierProvider<PlaceController, List<Place>>(
  (ref) => PlaceController(ref.watch(placeBoxProvider)),
);

final activeOiyasProvider = Provider<List<Oiya>>((ref) {
  final now = DateTime.now();
  return ref.watch(oiyaControllerProvider).where((oiya) => oiya.isActiveAt(now)).toList();
});

/// Set when a notification is tapped, so the app can open that oiya.
final pendingOiyaProvider = StateProvider<String?>((ref) => null);
