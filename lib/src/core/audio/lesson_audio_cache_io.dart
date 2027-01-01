import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<Directory> _cacheDir() async {
  final docs = await getApplicationDocumentsDirectory();
  final dir = Directory(p.join(docs.path, 'lesson_audio_cache'));
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  return dir;
}

/// Returns the local file path if [relativePath] (e.g. `audio/f1/abc.mp3`)
/// has already been cached on disk.
Future<String?> getCachedClipPath(String relativePath) async {
  final dir = await _cacheDir();
  final safeRel = relativePath.replaceAll('\\', '/').replaceFirst(RegExp(r'^/+'), '');
  final file = File(p.joinAll([dir.path, ...safeRel.split('/')]));
  if (await file.exists() && await file.length() > 0) {
    return file.path;
  }
  return null;
}

/// Persists downloaded MP3 [bytes] for [relativePath] and returns the path.
Future<String?> saveCachedClip(String relativePath, List<int> bytes) async {
  if (bytes.isEmpty) return null;
  final dir = await _cacheDir();
  final safeRel = relativePath.replaceAll('\\', '/').replaceFirst(RegExp(r'^/+'), '');
  final file = File(p.joinAll([dir.path, ...safeRel.split('/')]));
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}
