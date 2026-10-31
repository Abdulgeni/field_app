import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/pull_api.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/domain/json_fields.dart';
import 'package:field_app/domain/merge.dart';
import 'package:field_app/sync/conflict_store.dart';

enum ApplyResult { applied, ignored, missingParent }

/// Merges one remote change into the local database, atomically.
///
/// Server-originated writes create NO outbox rows. Each change is one
/// transaction covering the domain row, its conflict history, its review
/// items and the withdrawal of pending local edits that it settles.
final class RemoteApplier {
  RemoteApplier({required AppDatabase db, required IdGenerator ids})
    : _db = db,
      _conflicts = ConflictWriter(db: db, ids: ids);

  final AppDatabase _db;
  final ConflictWriter _conflicts;

  Future<ApplyResult> apply(RemoteChange change) {
    switch (change.entityType) {
      case EntityType.fieldRecord:
        return _db.transaction(() => _applyRecord(change));
      case EntityType.fieldForm:
        return _db.transaction(() => _applyForm(change));
      case EntityType.mediaAsset:
        return Future<ApplyResult>.value(ApplyResult.ignored);
    }
  }

  Future<ApplyResult> _applyRecord(RemoteChange change) async {
    final FieldRecord? row = await (_db.select(
      _db.fieldRecords,
    )..where((t) => t.id.equals(change.entityId))).getSingleOrNull();
    if (row == null) return _createRecord(change);
    final List<OutboxOp> pendingOps = await _pendingOps(
      EntityType.fieldRecord,
      change.entityId,
    );
    final RecordMergePlan plan = mergeRemoteRecordChange(
      local: LocalRecordSnapshot(
        data: decodeRecordData(row.dataJson),
        fieldTimestamps: decodeFieldStamps(row.fieldServerTimestampsJson),
        serverVersion: row.serverVersion,
        serverUpdatedAt: row.serverUpdatedAt,
        deleted: row.deletedAt != null,
        pending: _pendingEdits(pendingOps),
      ),
      change: change,
    );
    if (plan.ignored) return ApplyResult.ignored;
    await (_db.update(
      _db.fieldRecords,
    )..where((t) => t.id.equals(change.entityId))).write(
      FieldRecordsCompanion(
        dataJson: plan.dataChanged
            ? Value<String>(jsonEncode(plan.data))
            : const Value<String>.absent(),
        fieldServerTimestampsJson: Value<String>(
          jsonEncode(plan.fieldTimestamps),
        ),
        serverVersion: Value<int?>(plan.serverVersion),
        serverUpdatedAt: Value<DateTime?>(plan.serverUpdatedAt),
        deletedAt: plan.tombstoneAt == null
            ? const Value<DateTime?>.absent()
            : Value<DateTime?>(plan.tombstoneAt),
        updatedAt: plan.dataChanged
            ? Value<DateTime>(change.serverTs)
            : const Value<DateTime>.absent(),
      ),
    );
    for (final HistoryDraft draft in plan.history) {
      await _conflicts.addHistory(
        entityType: EntityType.fieldRecord,
        entityId: change.entityId,
        draft: draft,
        recordedAt: change.serverTs,
      );
    }
    for (final ReviewDraft draft in plan.reviews) {
      await _conflicts.addReview(
        entityType: EntityType.fieldRecord,
        entityId: change.entityId,
        draft: draft,
        createdAt: change.serverTs,
      );
    }
    await _settlePendingOps(
      EntityType.fieldRecord,
      change.entityId,
      pendingOps,
      strip: plan.stripFields,
      dropAll: plan.dropPendingOps,
      serverVersion: plan.serverVersion,
    );
    return ApplyResult.applied;
  }

  Future<ApplyResult> _createRecord(RemoteChange change) async {
    if (change.opType == OutboxOpType.delete) return ApplyResult.ignored;
    final String? formId = change.formId;
    if (formId == null) return ApplyResult.ignored;
    final FieldForm? form = await (_db.select(
      _db.fieldForms,
    )..where((t) => t.id.equals(formId))).getSingleOrNull();
    if (form == null) return ApplyResult.missingParent;
    final Map<String, Object?> data = <String, Object?>{
      for (final MapEntry<String, Object?> entry in change.fields.entries)
        if (entry.value != null) entry.key: entry.value,
    };
    final int ms = change.serverTs.millisecondsSinceEpoch;
    await _db
        .into(_db.fieldRecords)
        .insert(
          FieldRecordsCompanion.insert(
            id: change.entityId,
            formId: formId,
            createdAt: change.serverTs,
            updatedAt: change.serverTs,
            dataJson: Value<String>(jsonEncode(data)),
            fieldServerTimestampsJson: Value<String>(
              jsonEncode(<String, int>{
                for (final String key in data.keys) key: ms,
              }),
            ),
            serverVersion: Value<int?>(change.serverVersion),
            serverUpdatedAt: Value<DateTime?>(change.serverTs),
          ),
        );
    return ApplyResult.applied;
  }

  Future<ApplyResult> _applyForm(RemoteChange change) async {
    final FieldForm? row = await (_db.select(
      _db.fieldForms,
    )..where((t) => t.id.equals(change.entityId))).getSingleOrNull();
    if (row == null) return _createForm(change);
    final int knownVersion = row.serverVersion ?? 0;
    if (change.serverVersion <= knownVersion) return ApplyResult.ignored;
    final List<OutboxOp> pendingOps = await _pendingOps(
      EntityType.fieldForm,
      change.entityId,
    );
    final Map<String, PendingFieldEdit> pending = _pendingFormEdits(pendingOps);
    final DateTime? known = row.serverUpdatedAt;
    final int version = math.max(knownVersion, change.serverVersion);
    final DateTime updatedAt = known != null && known.isAfter(change.serverTs)
        ? known
        : change.serverTs;

    if (row.deletedAt != null) {
      if (change.opType != OutboxOpType.delete) {
        for (final MapEntry<String, Object?> entry in change.fields.entries) {
          await _conflicts.addHistory(
            entityType: EntityType.fieldForm,
            entityId: change.entityId,
            draft: HistoryDraft(
              fieldName: entry.key,
              losingValue: entry.value,
              winningValue: null,
              losingServerTs: change.serverTs,
              winningServerTs: change.serverTs,
              losingDeviceId: change.deviceId,
              losingUserId: change.userId,
              winningDeviceId: unknownParty,
              winningUserId: unknownParty,
              outcome: ConflictOutcome.lostToDelete,
            ),
            recordedAt: change.serverTs,
          );
        }
      }
      await _writeFormVersion(change.entityId, version, updatedAt);
      return ApplyResult.applied;
    }

    if (change.opType == OutboxOpType.delete) {
      for (final MapEntry<String, PendingFieldEdit> entry in pending.entries) {
        await _conflicts.addHistory(
          entityType: EntityType.fieldForm,
          entityId: change.entityId,
          draft: HistoryDraft(
            fieldName: entry.key,
            losingValue: entry.value.value,
            winningValue: null,
            losingServerTs: change.serverTs,
            winningServerTs: change.serverTs,
            losingDeviceId: entry.value.deviceId,
            losingUserId: entry.value.userId,
            winningDeviceId: change.deviceId,
            winningUserId: change.userId,
            outcome: ConflictOutcome.lostToDelete,
          ),
          recordedAt: change.serverTs,
        );
      }
      await _deleteOps(EntityType.fieldForm, change.entityId);
      await (_db.update(
        _db.fieldForms,
      )..where((t) => t.id.equals(change.entityId))).write(
        FieldFormsCompanion(
          deletedAt: Value<DateTime?>(change.serverTs),
          updatedAt: Value<DateTime>(change.serverTs),
          serverVersion: Value<int?>(version),
          serverUpdatedAt: Value<DateTime?>(updatedAt),
        ),
      );
      return ApplyResult.applied;
    }

    String? newName;
    String? newDefinition;
    for (final MapEntry<String, Object?> entry in change.fields.entries) {
      final String key = entry.key;
      if (key != 'name' && key != 'definition') continue;
      final PendingFieldEdit? mine = pending[key];
      if (mine != null) {
        await _conflicts.addHistory(
          entityType: EntityType.fieldForm,
          entityId: change.entityId,
          draft: HistoryDraft(
            fieldName: key,
            losingValue: entry.value,
            winningValue: mine.value,
            losingServerTs: change.serverTs,
            winningServerTs: change.serverTs,
            losingDeviceId: change.deviceId,
            losingUserId: change.userId,
            winningDeviceId: mine.deviceId,
            winningUserId: mine.userId,
            outcome: ConflictOutcome.lostByServerTimestamp,
          ),
          recordedAt: change.serverTs,
        );
        continue;
      }
      if (known != null && !change.serverTs.isAfter(known)) continue;
      final Object? value = entry.value;
      if (key == 'name' && value is String && value.trim().isNotEmpty) {
        newName = value;
      } else if (key == 'definition') {
        newDefinition = value is Map<Object?, Object?>
            ? jsonEncode(value)
            : (value is String ? value : null);
      }
    }
    await (_db.update(
      _db.fieldForms,
    )..where((t) => t.id.equals(change.entityId))).write(
      FieldFormsCompanion(
        name: newName == null
            ? const Value<String>.absent()
            : Value<String>(newName),
        definitionJson: newDefinition == null
            ? const Value<String>.absent()
            : Value<String>(newDefinition),
        updatedAt: newName != null || newDefinition != null
            ? Value<DateTime>(change.serverTs)
            : const Value<DateTime>.absent(),
        serverVersion: Value<int?>(version),
        serverUpdatedAt: Value<DateTime?>(updatedAt),
      ),
    );
    return ApplyResult.applied;
  }

  Future<ApplyResult> _createForm(RemoteChange change) async {
    if (change.opType == OutboxOpType.delete) return ApplyResult.ignored;
    final Object? name = change.fields['name'];
    if (name is! String || name.trim().isEmpty) return ApplyResult.ignored;
    final Object? definition = change.fields['definition'];
    final String definitionJson = definition is Map<Object?, Object?>
        ? jsonEncode(definition)
        : (definition is String ? definition : '{}');
    await _db
        .into(_db.fieldForms)
        .insert(
          FieldFormsCompanion.insert(
            id: change.entityId,
            name: name,
            definitionJson: definitionJson,
            createdAt: change.serverTs,
            updatedAt: change.serverTs,
            serverVersion: Value<int?>(change.serverVersion),
            serverUpdatedAt: Value<DateTime?>(change.serverTs),
          ),
        );
    return ApplyResult.applied;
  }

  Future<void> _writeFormVersion(
    String id,
    int version,
    DateTime updatedAt,
  ) async {
    await (_db.update(_db.fieldForms)..where((t) => t.id.equals(id))).write(
      FieldFormsCompanion(
        serverVersion: Value<int?>(version),
        serverUpdatedAt: Value<DateTime?>(updatedAt),
      ),
    );
  }

  Future<List<OutboxOp>> _pendingOps(EntityType type, String entityId) {
    return (_db.select(_db.outboxOps)
          ..where(
            (t) =>
                t.entityType.equalsValue(type) &
                t.entityId.equals(entityId) &
                t.status.equalsValue(OutboxStatus.pending),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
        .get();
  }

  Map<String, Object?> _payloadOf(OutboxOp op) {
    try {
      return decodeJsonObject(op.payload);
    } on FormatException {
      return <String, Object?>{};
    }
  }

  Map<String, Object?> _fieldsOf(Map<String, Object?> payload) {
    final Object? fields = payload['fields'];
    return fields is Map<Object?, Object?>
        ? Map<String, Object?>.from(fields)
        : <String, Object?>{};
  }

  Map<String, PendingFieldEdit> _pendingEdits(List<OutboxOp> ops) {
    final Map<String, PendingFieldEdit> edits = <String, PendingFieldEdit>{};
    for (final OutboxOp op in ops) {
      if (op.opType == OutboxOpType.delete) continue;
      _fieldsOf(_payloadOf(op)).forEach((String field, Object? value) {
        edits[field] = PendingFieldEdit(
          value: value,
          deviceId: op.deviceId,
          userId: op.userId,
        );
      });
    }
    return edits;
  }

  Map<String, PendingFieldEdit> _pendingFormEdits(List<OutboxOp> ops) {
    final Map<String, PendingFieldEdit> edits = <String, PendingFieldEdit>{};
    for (final OutboxOp op in ops) {
      if (op.opType == OutboxOpType.delete) continue;
      final Map<String, Object?> payload = _payloadOf(op);
      for (final String key in <String>['name', 'definition']) {
        if (payload.containsKey(key)) {
          edits[key] = PendingFieldEdit(
            value: payload[key],
            deviceId: op.deviceId,
            userId: op.userId,
          );
        }
      }
    }
    return edits;
  }

  Future<void> _deleteOps(EntityType type, String entityId) async {
    await (_db.delete(_db.outboxOps)..where(
          (t) =>
              t.entityType.equalsValue(type) &
              t.entityId.equals(entityId) &
              (t.status.equalsValue(OutboxStatus.pending) |
                  t.status.equalsValue(OutboxStatus.dead)),
        ))
        .go();
  }

  Future<void> _settlePendingOps(
    EntityType type,
    String entityId,
    List<OutboxOp> ops, {
    required Set<String> strip,
    required bool dropAll,
    required int serverVersion,
  }) async {
    if (dropAll) {
      await _deleteOps(type, entityId);
      return;
    }
    for (final OutboxOp op in ops) {
      final Map<String, Object?> payload = _payloadOf(op);
      final Map<String, Object?> fields = _fieldsOf(payload);
      final bool hadFields = fields.isNotEmpty;
      bool stripped = false;
      for (final String field in strip) {
        if (fields.remove(field) != null) stripped = true;
      }
      if (stripped && op.opType == OutboxOpType.update && fields.isEmpty) {
        await (_db.delete(
          _db.outboxOps,
        )..where((t) => t.seq.equals(op.seq))).go();
        continue;
      }
      final bool rebase =
          op.opType != OutboxOpType.create &&
          (op.baseServerVersion ?? 0) < serverVersion;
      if (!stripped && !rebase) continue;
      await (_db.update(
        _db.outboxOps,
      )..where((t) => t.seq.equals(op.seq))).write(
        OutboxOpsCompanion(
          payload: stripped && hadFields
              ? Value<String>(
                  jsonEncode(<String, Object?>{...payload, 'fields': fields}),
                )
              : const Value<String>.absent(),
          baseServerVersion: rebase
              ? Value<int?>(serverVersion)
              : const Value<int?>.absent(),
        ),
      );
    }
  }
}
