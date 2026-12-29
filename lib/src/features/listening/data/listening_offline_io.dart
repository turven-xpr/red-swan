import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<Directory> _offlineDir() async {
  final docs = await getApplicationDocumentsDirectory();
  final dir = Directory(p.join(docs.path, 'listening_offline'));
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  return dir;
}

Future<String?> saveAudioFile(String key, List<int> bytes) async {
  final dir = await _offlineDir();
  final file = File(p.join(dir.path, '$key.mp3'));
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

Future<String?> saveTextFile(String key, String content) async {
  final dir = await _offlineDir();
  final file = File(p.join(dir.path, '$key.json'));
  await file.writeAsString(content, flush: true);
  return file.path;
}

Future<String?> existingFilePath(String path) async {
  final file = File(path);
  return await file.exists() ? file.path : null;
}

Future<String?> readTextFile(String path) async {
  final file = File(path);
  if (!await file.exists()) return null;
  return file.readAsString();
}
