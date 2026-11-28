import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class Photos {
  Photos._();

  static const _channel = MethodChannel('oiya/photos');
  static Future<String?> take() async {
    final shot = await _channel.invokeMethod<String>('take');
    if (shot == null) return null;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'photos'));
    if (!await dir.exists()) await dir.create(recursive: true);
    final path = p.join(dir.path, '${const Uuid().v4()}.jpg');
    await File(shot).copy(path);
    await File(shot).delete();
    return path;
  }

  static Future<void> delete(String? path) async {
    if (path == null) return;
    try {
      await File(path).delete();
    } catch (_) {}
  }
}
