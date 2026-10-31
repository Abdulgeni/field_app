// ignore_for_file: prefer_initializing_formals
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/repositories/repository_exceptions.dart';
import 'package:field_app/data/repositories/write_domain_and_enqueue.dart';
import 'package:field_app/domain/json_fields.dart';

/// Reads and writes collected records.
final class RecordRepository {
  RecordRepository({
    required AppDatabase db,
    required OutboxWriter writer,
    required Clock clock,
    required IdGenerator ids,
  }) : _db = db,
       _writer = writer,
       _clock = clock,
       _ids = ids;

  final AppDatabase _db;
  final OutboxWriter _writer;
  final Clock _clock;
  final IdGenerator _ids;

  Stream<List<FieldRecord>> watchRecordsForForm(String formId) {
    return (_db.select(_db.fieldRecords)
          ..where((t) => t.formId.equals(formId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.updatedAt),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  Stream<FieldRecord?> watchRecord(String id) {
    return (_db.select(_db.fieldRecords)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .watchSingleOrNull();
  }

  Future<String> createRecord({
    required String formId,
    required Map<String, Object?> fields,
  }) {
    final String id = _ids.newId();
    final DateTime now = _clock.now();
    return _writer.writeDomainAndEnqueue<String>(() async {
      final FieldForm? form = await (_db.select(
        _db.fieldForms,
      )..where((t) => t.id.equals(formId))).getSingleOrNull();
      if (form == null) {
        throw EntityNotFoundException(EntityType.fieldForm, formId);
      }
      if (form.deletedAt != null) {
        throw EntityDeletedException(EntityType.fieldForm, formId);
      }
      await _db
          .into(_db.fieldRecords)
          .insert(
            FieldRecordsCompanion.insert(
              id: id,
              formId: formId,
              dataJson: Value<String>(jsonEncode(fields)),
              createdAt: now,
              updatedAt: now,
            ),
          );
      return DomainChange<String>(
        result: id,
        outbox: OutboxDraft(
          entityType: EntityType.fieldRecord,
          entityId: id,
          opType: OutboxOpType.create,
          payload: <String, Object?>{'formId': formId, 'fields': fields},
        ),
      );
    });
  }

  Future<bool> updateRecord(String id, Map<String, Object?> changes) async {
    final DateTime now = _clock.now();
    try {
      return await _writer.writeDomainAndEnqueue<bool>(() async {
        final FieldRecord row = await _requireLive(id);
        final Map<String, Object?> current = decodeJsonObject(row.dataJson);
        final Map<String, Object?> changed = changedFields(current, changes);
        if (changed.isEmpty) {
          throw const NothingToWrite();
        }
        final Map<String, Object?> merged = <String, Object?>{
          ...current,
          ...changed,
        };
        await (_db.update(
          _db.fieldRecords,
        )..where((t) => t.id.equals(id))).write(
          FieldRecordsCompanion(
            dataJson: Value<String>(jsonEncode(merged)),
            updatedAt: Value<DateTime>(now),
          ),
        );
        return DomainChange<bool>(
          result: true,
          outbox: OutboxDraft(
            entityType: EntityType.fieldRecord,
            entityId: id,
            opType: OutboxOpType.update,
            payload: <String, Object?>{'fields': changed},
            baseServerVersion: row.serverVersion,
          ),
        );
      });
    } on NothingToWrite {
      return false;
    }
  }

  Future<bool> deleteRecord(String id) async {
    final DateTime now = _clock.now();
    try {
      return await _writer.writeDomainAndEnqueue<bool>(() async {
        final FieldRecord? row = await (_db.select(
          _db.fieldRecords,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (row == null) {
          throw EntityNotFoundException(EntityType.fieldRecord, id);
        }
        if (row.deletedAt != null) {
          throw const NothingToWrite();
        }
        await (_db.update(
          _db.fieldRecords,
        )..where((t) => t.id.equals(id))).write(
          FieldRecordsCompanion(
            deletedAt: Value<DateTime?>(now),
            updatedAt: Value<DateTime>(now),
          ),
        );
        return DomainChange<bool>(
          result: true,
          outbox: OutboxDraft(
            entityType: EntityType.fieldRecord,
            entityId: id,
            opType: OutboxOpType.delete,
            payload: const <String, Object?>{},
            baseServerVersion: row.serverVersion,
          ),
        );
      });
    } on NothingToWrite {
      return false;
    }
  }

  Future<FieldRecord> _requireLive(String id) async {
    final FieldRecord? row = await (_db.select(
      _db.fieldRecords,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw EntityNotFoundException(EntityType.fieldRecord, id);
    }
    if (row.deletedAt != null) {
      throw EntityDeletedException(EntityType.fieldRecord, id);
    }
    return row;
  }
}
