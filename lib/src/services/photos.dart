import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class Photos {
  Photos._();

  static final _picker = ImagePicker();

  static Future<String?> take() async {
    final shot = await _picker.pickImage(source: ImageSource.camera, maxWidth: 1600, imageQuality: 72);
    if (shot == null) return null;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'photos'));
    if (!await dir.exists()) await dir.create(recursive: true);
    final path = p.join(dir.path, '${const Uuid().v4()}.jpg');
    await File(shot.path).copy(path);
    return path;
  }

  static Future<void> delete(String? path) async {
    if (path == null) return;
    try {
      await File(path).delete();
    } catch (_) {}
  }
}
