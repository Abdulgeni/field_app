// ignore_for_file: prefer_initializing_formals
import 'package:drift/drift.dart';
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';

final class MediaPick {
  const MediaPick({this.asset, this.nextWake});
  final MediaAsset? asset;
  final DateTime? nextWake;
}

/// Every state change of a media asset made by the upload engine.
///
/// Eligible = pending, not removed, record server-acked and not deleted.
final class MediaStore {
  MediaStore({required AppDatabase db, required Clock clock})
    : _db = db,
      _clock = clock;

  final AppDatabase _db;
  final Clock _clock;

  static const int maxReasonLength = 200;

  Future<List<MediaAsset>> _eligibleAssets() async {
    final query =
        _db.select(_db.mediaAssets).join(<Join<HasResultSet, dynamic>>[
            innerJoin(
              _db.fieldRecords,
              _db.fieldRecords.id.equalsExp(_db.mediaAssets.recordId),
            ),
          ])
          ..where(
            _db.mediaAssets.status.equalsValue(MediaStatus.pending) &
                _db.mediaAssets.deletedAt.isNull() &
                _db.fieldRecords.deletedAt.isNull() &
                _db.fieldRecords.serverVersion.isNotNull(),
          )
          ..orderBy(<OrderingTerm>[
            OrderingTerm.asc(_db.mediaAssets.createdAt),
            OrderingTerm.asc(_db.mediaAssets.id),
          ]);
    final rows = await query.get();
    return <MediaAsset>[for (final row in rows) row.readTable(_db.mediaAssets)];
  }

  Future<MediaPick> pickNext(DateTime now) async {
    DateTime? wake;
    for (final MediaAsset asset in await _eligibleAssets()) {
      final DateTime? due = asset.nextAttemptAt;
      if (due == null || !due.isAfter(now)) {
        return MediaPick(asset: asset, nextWake: wake);
      }
      if (wake == null || due.isBefore(wake)) wake = due;
    }
    return MediaPick(nextWake: wake);
  }

  Future<bool> hasUploadableWork() async =>
      (await _eligibleAssets()).isNotEmpty;

  Future<bool> markUploading(MediaAsset asset) async {
    final int changed =
        await (_db.update(_db.mediaAssets)..where(
              (t) =>
                  t.id.equals(asset.id) &
                  t.status.equalsValue(MediaStatus.pending),
            ))
            .write(
              MediaAssetsCompanion(
                status: const Value<MediaStatus>(MediaStatus.uploading),
                attemptCount: Value<int>(asset.attemptCount + 1),
                updatedAt: Value<DateTime>(_clock.now()),
              ),
            );
    return changed == 1;
  }

  Future<void> markUploaded(MediaAsset asset, String serverMediaId) async {
    await (_db.update(
      _db.mediaAssets,
    )..where((t) => t.id.equals(asset.id))).write(
      MediaAssetsCompanion(
        status: const Value<MediaStatus>(MediaStatus.uploaded),
        serverMediaId: Value<String?>(serverMediaId),
        nextAttemptAt: const Value<DateTime?>(null),
        lastError: const Value<String?>(null),
        updatedAt: Value<DateTime>(_clock.now()),
      ),
    );
  }

  Future<void> scheduleRetry(
    MediaAsset asset, {
    required DateTime nextAttemptAt,
    required String reason,
  }) async {
    await (_db.update(
      _db.mediaAssets,
    )..where((t) => t.id.equals(asset.id))).write(
      MediaAssetsCompanion(
        status: const Value<MediaStatus>(MediaStatus.pending),
        nextAttemptAt: Value<DateTime?>(nextAttemptAt),
        lastError: Value<String?>(_clip(reason)),
        updatedAt: Value<DateTime>(_clock.now()),
      ),
    );
  }

  Future<void> markFailed(MediaAsset asset, String reason) async {
    await (_db.update(
      _db.mediaAssets,
    )..where((t) => t.id.equals(asset.id))).write(
      MediaAssetsCompanion(
        status: const Value<MediaStatus>(MediaStatus.failed),
        nextAttemptAt: const Value<DateTime?>(null),
        lastError: Value<String?>(_clip(reason)),
        updatedAt: Value<DateTime>(_clock.now()),
      ),
    );
  }

  Future<int> recoverUploading() {
    return (_db.update(
      _db.mediaAssets,
    )..where((t) => t.status.equalsValue(MediaStatus.uploading))).write(
      MediaAssetsCompanion(
        status: const Value<MediaStatus>(MediaStatus.pending),
        nextAttemptAt: const Value<DateTime?>(null),
        updatedAt: Value<DateTime>(_clock.now()),
      ),
    );
  }

  String _clip(String reason) => reason.length <= maxReasonLength
      ? reason
      : reason.substring(0, maxReasonLength);
}
