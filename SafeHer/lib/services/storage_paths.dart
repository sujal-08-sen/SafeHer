import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../utils/date_labels.dart';

/// Recordings live in the app's own documents folder, so no storage
/// permission is needed on Android 10+ and nothing leaks into the gallery.
class StoragePaths {
  const StoragePaths._();

  static Future<Directory> _folder(String child) async {
    final Directory base = await getApplicationDocumentsDirectory();
    final Directory dir = Directory('${base.path}/SafeHer/$child');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<Directory> audioDir() => _folder('audio');

  static Future<Directory> videoDir() => _folder('video');

  static String stamp() => DateLabels.fileStamp(DateTime.now());

  static Future<List<File>> listRecordings() async {
    final List<File> files = <File>[];
    for (final Directory dir in <Directory>[
      await audioDir(),
      await videoDir()
    ]) {
      if (!await dir.exists()) continue;
      files.addAll(await dir
          .list()
          .where((e) => e is File)
          .cast<File>()
          .toList());
    }
    files.sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  static Future<int> clearRecordings() async {
    int removed = 0;
    for (final Directory dir in <Directory>[
      await audioDir(),
      await videoDir()
    ]) {
      if (!await dir.exists()) continue;
      await for (final FileSystemEntity entity in dir.list()) {
        try {
          await entity.delete(recursive: true);
          removed++;
        } catch (_) {
          // A file may still be held open by the recorder; skip it.
        }
      }
    }
    return removed;
  }
}
