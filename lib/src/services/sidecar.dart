import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/oiya.dart';

/// The headless geofence engine cannot open Hive, so each fence gets a
/// small JSON file with everything a notification needs.
class Sidecar {
  Sidecar._();

  static const _folder = 'oiya_geofences';

  static Future<Directory> _dir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, _folder));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<void> write(Oiya oiya) async {
    final near = oiya.nearTrigger;
    if (near == null) return;
    final dir = await _dir();
    await File(p.join(dir.path, '${oiya.id}.json')).writeAsString(
      jsonEncode({
        'id': oiya.id,
        'title': oiya.title,
        'body': near.label == null ? 'you are near.' : 'you are near ${near.label}.',
        'photoPath': oiya.photoPath,
      }),
    );
  }

  static Future<Map<String, dynamic>?> read(String oiyaId) async {
    try {
      final dir = await _dir();
      final file = File(p.join(dir.path, '$oiyaId.json'));
      if (!await file.exists()) return null;
      return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> remove(String oiyaId) async {
    try {
      final dir = await _dir();
      final file = File(p.join(dir.path, '$oiyaId.json'));
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
