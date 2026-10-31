import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Default folder for media files: `media/` under app support dir.
Future<Directory> defaultMediaDirectory() async {
  final Directory base = await getApplicationSupportDirectory();
  return Directory(p.join(base.path, 'media'));
}

/// Reads and writes media files, and only inside one managed folder.
///
/// Every operation refuses paths outside the folder, so a tampered
/// database path can never read or delete files elsewhere. Files are NOT
/// encrypted (documented trade-off; OS sandbox + device encryption).
final class MediaFileStore {
  MediaFileStore({required Future<Directory> Function() root}) : _root = root;
  final Future<Directory> Function() _root;

  static final RegExp _safeId = RegExp(r'^[A-Za-z0-9-]{1,64}$');
  static final RegExp _safeExtension = RegExp(r'^[a-z0-9]{1,5}$');

  Future<File> write({
    required String mediaId,
    required List<int> bytes,
    required String extension,
  }) async {
    if (!_safeId.hasMatch(mediaId)) {
      throw ArgumentError.value(mediaId.length, 'mediaId.length', 'unsafe id');
    }
    if (!_safeExtension.hasMatch(extension)) {
      throw ArgumentError.value(extension, 'extension', 'unsafe extension');
    }
    final Directory root = await _root();
    await root.create(recursive: true);
    final File file = File(p.join(root.path, '$mediaId.$extension'));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  Future<bool> exists(String path) async {
    if (!await _isManaged(path)) return false;
    return File(path).exists();
  }

  Future<bool> delete(String path) async {
    if (!await _isManaged(path)) return false;
    final File file = File(path);
    if (!await file.exists()) return false;
    await file.delete();
    return true;
  }

  Future<bool> _isManaged(String path) async {
    final Directory root = await _root();
    return p.isWithin(root.path, path);
  }
}
