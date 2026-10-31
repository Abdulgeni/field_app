// ignore_for_file: prefer_initializing_formals
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/domain/merge.dart';

/// Writes conflict history rows and manual review items.
///
/// Values contain user data and are never logged. Methods do NOT open
/// their own transaction: callers call them inside theirs, so a conflict
/// row and the change that caused it commit or fail together.
final class ConflictWriter {
  ConflictWriter({required AppDatabase db, required IdGenerator ids})
    : _db = db,
      _ids = ids;

  final AppDatabase _db;
  final IdGenerator _ids;

  Future<void> addHistory({
    required EntityType entityType,
    required String entityId,
    required HistoryDraft draft,
    required DateTime recordedAt,
  }) async {
    await _db
        .into(_db.conflictHistories)
        .insert(
          ConflictHistoriesCompanion.insert(
            id: _ids.newId(),
            entityType: entityType,
            entityId: entityId,
            fieldName: draft.fieldName,
            losingValue: jsonEncode(draft.losingValue),
            winningValue: jsonEncode(draft.winningValue),
            losingServerTs: draft.losingServerTs,
            winningServerTs: draft.winningServerTs,
            losingDeviceId: draft.losingDeviceId,
            losingUserId: draft.losingUserId,
            winningDeviceId: draft.winningDeviceId,
            winningUserId: draft.winningUserId,
            outcome: draft.outcome,
            recordedAt: recordedAt,
          ),
        );
  }

  Future<void> addReview({
    required EntityType entityType,
    required String entityId,
    required ReviewDraft draft,
    required DateTime createdAt,
  }) async {
    final ManualReviewItem? open =
        await (_db.select(_db.manualReviewItems)
              ..where(
                (t) =>
                    t.entityType.equalsValue(entityType) &
                    t.entityId.equals(entityId) &
                    t.fieldName.equals(draft.fieldName) &
                    t.status.equalsValue(ReviewStatus.open),
              )
              ..limit(1))
            .getSingleOrNull();
    if (open != null) {
      await (_db.update(
        _db.manualReviewItems,
      )..where((t) => t.id.equals(open.id))).write(
        ManualReviewItemsCompanion(
          remoteValue: Value<String>(jsonEncode(draft.remoteValue)),
          remoteServerTs: Value<DateTime>(draft.remoteServerTs),
          remoteDeviceId: Value<String>(draft.remoteDeviceId),
          remoteUserId: Value<String>(draft.remoteUserId),
        ),
      );
      return;
    }
    await _db
        .into(_db.manualReviewItems)
        .insert(
          ManualReviewItemsCompanion.insert(
            id: _ids.newId(),
            entityType: entityType,
            entityId: entityId,
            fieldName: draft.fieldName,
            localValue: jsonEncode(draft.localValue),
            remoteValue: jsonEncode(draft.remoteValue),
            localServerTs: Value<DateTime?>(draft.localServerTs),
            remoteServerTs: draft.remoteServerTs,
            localDeviceId: draft.localDeviceId,
            localUserId: draft.localUserId,
            remoteDeviceId: draft.remoteDeviceId,
            remoteUserId: draft.remoteUserId,
            createdAt: createdAt,
          ),
        );
  }
}
