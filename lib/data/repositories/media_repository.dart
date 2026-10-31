import 'package:drift/drift.dart';
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/media/image_compressor.dart';
import 'package:field_app/data/media/media_file_store.dart';
import 'package:field_app/data/repositories/repository_exceptions.dart';
import 'package:field_app/domain/image_format.dart';

/// Thrown when a compressed photo is still bigger than the limit.
final class MediaTooLargeException implements Exception {
  const MediaTooLargeException(this.byteSize, this.maxBytes);
  final int byteSize;
  final int maxBytes;
  @override
  String toString() => 'MediaTooLargeException: $byteSize > $maxBytes bytes';
}

/// Attaches photos to records and manages them locally.
///
/// Photos have their own queue, so a failing upload never blocks form
/// sync. Compression runs before the database write; a failed write
/// removes the file again.
final class MediaRepository {
  MediaRepository({
    required AppDatabase db,
    required ImageCompressor compressor,
    required MediaFileStore files,
    required Clock clock,
    required IdGenerator ids,
    this.maxBytes = 10 * 1024 * 1024,
  })  : _db = db,
        _compressor = compressor,
        _files = files,
        _clock = clock,
        _ids = ids;

  final int maxBytes;
  final AppDatabase _db;
  final ImageCompressor _compressor;
  final MediaFileStore _files;
  final Clock _clock;
  final IdGenerator _ids;

  Stream<List<MediaAsset>> watchForRecord(String recordId) {
    return (_db.select(_db.mediaAssets)
          ..where((t) => t.recordId.equals(recordId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.asc(t.createdAt),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  Future<String> attachPhoto({
    required String recordId,
    required String fieldName,
    required String sourcePath,
  }) async {
    final FieldRecord? record = await (_db.select(_db.fieldRecords)
          ..where((t) => t.id.equals(recordId)))
        .getSingleOrNull();
    if (record == null) {
      throw EntityNotFoundException(EntityType.fieldRecord, recordId);
    }
    if (record.deletedAt != null) {
      throw EntityDeletedException(EntityType.fieldRecord, recordId);
    }
    final CompressedImage image = await _compressor.compress(sourcePath);
    if (image.bytes.length > maxBytes) {
      throw MediaTooLargeException(image.bytes.length, maxBytes);
    }
    final String id = _ids.newId();
    final DateTime now = _clock.now();
    final file = await _files.write(
      mediaId: id,
      bytes: image.bytes,
      extension: extensionForMime(image.mimeType),
    );
    try {
      await _db.into(_db.mediaAssets).insert(
            MediaAssetsCompanion.insert(
              id: id,
              recordId: recordId,
              fieldName: fieldName,
              localPath: file.path,
              byteSize: image.bytes.length,
              createdAt: now,
              updatedAt: now,
              mimeType: Value<String>(image.mimeType),
            ),
          );
    } on Object {
      await _files.delete(file.path);
      rethrow;
    }
    return id;
  }

  Future<bool> deleteAsset(String id) async {
    final MediaAsset? row = await (_db.select(_db.mediaAssets)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (row == null || row.deletedAt != null) return false;
    final DateTime now = _clock.now();
    await (_db.update(_db.mediaAssets)..where((t) => t.id.equals(id))).write(
      MediaAssetsCompanion(
        deletedAt: Value<DateTime?>(now),
        updatedAt: Value<DateTime>(now),
      ),
    );
    try {
      await _files.delete(row.localPath);
    } on Object {
      // leftover file is harmless
    }
    return true;
  }

  Future<bool> retry(String id) async {
    final int changed = await (_db.update(_db.mediaAssets)
          ..where(
            (t) =>
                t.id.equals(id) &
                t.deletedAt.isNull() &
                (t.status.equalsValue(MediaStatus.failed) |
                    t.status.equalsValue(MediaStatus.pending)),
          ))
        .write(
      MediaAssetsCompanion(
        status: const Value<MediaStatus>(MediaStatus.pending),
        attemptCount: const Value<int>(0),
        nextAttemptAt: const Value<DateTime?>(null),
        lastError: const Value<String?>(null),
        updatedAt: Value<DateTime>(_clock.now()),
      ),
    );
    return changed == 1;
  }
}
