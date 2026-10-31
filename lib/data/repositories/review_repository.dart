// ignore_for_file: prefer_initializing_formals
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/repositories/repository_exceptions.dart';
import 'package:field_app/data/repositories/write_domain_and_enqueue.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/domain/json_fields.dart';
import 'package:field_app/domain/merge.dart';
import 'package:field_app/sync/conflict_store.dart';

/// The signature of "resolve this review item".
typedef ReviewResolver = Future<bool> Function(
  String itemId,
  ReviewResolution resolution, {
  Object? customValue,
});

/// Reads the review queue and conflict history, and resolves collisions.
///
/// Every value that is not kept goes to the conflict history.
final class ReviewRepository {
  ReviewRepository({
    required AppDatabase db,
    required OutboxWriter writer,
    required Clock clock,
    required IdGenerator ids,
  }) : _db = db,
       _writer = writer,
       _clock = clock,
       _conflicts = ConflictWriter(db: db, ids: ids);

  final AppDatabase _db;
  final OutboxWriter _writer;
  final Clock _clock;
  final ConflictWriter _conflicts;

  Stream<List<ManualReviewItem>> watchOpen() {
    return (_db.select(_db.manualReviewItems)
          ..where((t) => t.status.equalsValue(ReviewStatus.open))
          ..orderBy([
            (t) => OrderingTerm.asc(t.createdAt),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  Stream<List<ConflictHistory>> watchHistory({int limit = 200}) {
    return (_db.select(_db.conflictHistories)
          ..orderBy([
            (t) => OrderingTerm.desc(t.recordedAt),
            (t) => OrderingTerm.asc(t.id),
          ])
          ..limit(limit))
        .watch();
  }

  Future<bool> resolve(
    String itemId,
    ReviewResolution resolution, {
    Object? customValue,
  }) async {
    final ManualReviewItem? item = await (_db.select(
      _db.manualReviewItems,
    )..where((t) => t.id.equals(itemId))).getSingleOrNull();
    if (item == null || item.status != ReviewStatus.open) return false;
    final Object? chosen = switch (resolution) {
      ReviewResolution.keptLocal => _decode(item.localValue),
      ReviewResolution.keptRemote => _decode(item.remoteValue),
      ReviewResolution.custom => customValue,
    };
    final DateTime now = _clock.now();
    if (item.entityType == EntityType.fieldRecord &&
        resolution != ReviewResolution.keptRemote) {
      final FieldRecord? record = await (_db.select(
        _db.fieldRecords,
      )..where((t) => t.id.equals(item.entityId))).getSingleOrNull();
      if (record == null) {
        throw EntityNotFoundException(EntityType.fieldRecord, item.entityId);
      }
      if (record.deletedAt != null) {
        throw EntityDeletedException(EntityType.fieldRecord, item.entityId);
      }
      final Map<String, Object?> data = decodeRecordData(record.dataJson);
      if (!jsonValuesEqual(data[item.fieldName], chosen)) {
        await _writer.writeDomainAndEnqueue<bool>(() async {
          await _markResolved(item, resolution, chosen, now);
          final Map<String, Object?> merged = <String, Object?>{...data};
          if (chosen == null) {
            merged.remove(item.fieldName);
          } else {
            merged[item.fieldName] = chosen;
          }
          await (_db.update(
            _db.fieldRecords,
          )..where((t) => t.id.equals(record.id))).write(
            FieldRecordsCompanion(
              dataJson: Value<String>(jsonEncode(merged)),
              updatedAt: Value<DateTime>(now),
            ),
          );
          return DomainChange<bool>(
            result: true,
            outbox: OutboxDraft(
              entityType: EntityType.fieldRecord,
              entityId: record.id,
              opType: OutboxOpType.update,
              payload: <String, Object?>{
                'fields': <String, Object?>{item.fieldName: chosen},
              },
              baseServerVersion: record.serverVersion,
            ),
          );
        });
        return true;
      }
    }
    await _db.transaction(() => _markResolved(item, resolution, chosen, now));
    return true;
  }

  Future<void> _markResolved(
    ManualReviewItem item,
    ReviewResolution resolution,
    Object? chosen,
    DateTime now,
  ) async {
    await (_db.update(
      _db.manualReviewItems,
    )..where((t) => t.id.equals(item.id))).write(
      ManualReviewItemsCompanion(
        status: const Value<ReviewStatus>(ReviewStatus.resolved),
        resolution: Value<ReviewResolution?>(resolution),
        resolvedValue: Value<String?>(jsonEncode(chosen)),
        resolvedAt: Value<DateTime?>(now),
      ),
    );
    final DateTime detected = item.createdAt;
    if (resolution != ReviewResolution.keptLocal) {
      await _conflicts.addHistory(
        entityType: item.entityType,
        entityId: item.entityId,
        draft: HistoryDraft(
          fieldName: item.fieldName,
          losingValue: _decode(item.localValue),
          winningValue: chosen,
          losingServerTs: item.localServerTs ?? detected,
          winningServerTs: item.remoteServerTs,
          losingDeviceId: item.localDeviceId,
          losingUserId: item.localUserId,
          winningDeviceId: resolution == ReviewResolution.keptRemote
              ? item.remoteDeviceId
              : item.localDeviceId,
          winningUserId: resolution == ReviewResolution.keptRemote
              ? item.remoteUserId
              : item.localUserId,
          outcome: ConflictOutcome.discardedByReviewer,
        ),
        recordedAt: now,
      );
    }
    if (resolution != ReviewResolution.keptRemote) {
      await _conflicts.addHistory(
        entityType: item.entityType,
        entityId: item.entityId,
        draft: HistoryDraft(
          fieldName: item.fieldName,
          losingValue: _decode(item.remoteValue),
          winningValue: chosen,
          losingServerTs: item.remoteServerTs,
          winningServerTs: detected,
          losingDeviceId: item.remoteDeviceId,
          losingUserId: item.remoteUserId,
          winningDeviceId: item.localDeviceId,
          winningUserId: item.localUserId,
          outcome: ConflictOutcome.discardedByReviewer,
        ),
        recordedAt: now,
      );
    }
  }

  Object? _decode(String json) {
    try {
      return jsonDecode(json);
    } on FormatException {
      return json;
    }
  }
}
