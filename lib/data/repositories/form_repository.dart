// ignore_for_file: prefer_initializing_formals
import 'package:drift/drift.dart';
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/repositories/repository_exceptions.dart';
import 'package:field_app/data/repositories/write_domain_and_enqueue.dart';
import 'package:field_app/domain/json_fields.dart';

/// Reads and writes form definitions.
final class FormRepository {
  FormRepository({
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

  Stream<List<FieldForm>> watchForms() {
    return (_db.select(_db.fieldForms)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Stream<FieldForm?> watchForm(String id) {
    return (_db.select(_db.fieldForms)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .watchSingleOrNull();
  }

  Future<String> createForm({
    required String name,
    required String definitionJson,
  }) {
    final String cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw ArgumentError('form name must not be empty');
    }
    final Map<String, Object?> definition = decodeJsonObject(definitionJson);
    final String id = _ids.newId();
    final DateTime now = _clock.now();
    return _writer.writeDomainAndEnqueue<String>(() async {
      await _db
          .into(_db.fieldForms)
          .insert(
            FieldFormsCompanion.insert(
              id: id,
              name: cleanName,
              definitionJson: definitionJson,
              createdAt: now,
              updatedAt: now,
            ),
          );
      return DomainChange<String>(
        result: id,
        outbox: OutboxDraft(
          entityType: EntityType.fieldForm,
          entityId: id,
          opType: OutboxOpType.create,
          payload: <String, Object?>{
            'name': cleanName,
            'definition': definition,
            'definitionVersion': 1,
          },
        ),
      );
    });
  }

  Future<bool> updateForm(
    String id, {
    String? name,
    String? definitionJson,
  }) async {
    final String? cleanName = name?.trim();
    if (cleanName != null && cleanName.isEmpty) {
      throw ArgumentError('form name must not be empty');
    }
    final Map<String, Object?>? newDefinition = definitionJson == null
        ? null
        : decodeJsonObject(definitionJson);
    final DateTime now = _clock.now();
    try {
      return await _writer.writeDomainAndEnqueue<bool>(() async {
        final FieldForm row = await _requireLive(id);
        final Map<String, Object?> changes = <String, Object?>{};
        String? nameToWrite;
        String? definitionToWrite;
        if (cleanName != null && cleanName != row.name) {
          changes['name'] = cleanName;
          nameToWrite = cleanName;
        }
        if (definitionJson != null &&
            newDefinition != null &&
            !jsonValuesEqual(
              decodeJsonObject(row.definitionJson),
              newDefinition,
            )) {
          changes['definition'] = newDefinition;
          definitionToWrite = definitionJson;
        }
        if (changes.isEmpty) {
          throw const NothingToWrite();
        }
        await (_db.update(_db.fieldForms)..where((t) => t.id.equals(id))).write(
          FieldFormsCompanion(
            name: nameToWrite == null
                ? const Value<String>.absent()
                : Value<String>(nameToWrite),
            definitionJson: definitionToWrite == null
                ? const Value<String>.absent()
                : Value<String>(definitionToWrite),
            updatedAt: Value<DateTime>(now),
          ),
        );
        return DomainChange<bool>(
          result: true,
          outbox: OutboxDraft(
            entityType: EntityType.fieldForm,
            entityId: id,
            opType: OutboxOpType.update,
            payload: changes,
            baseServerVersion: row.serverVersion,
          ),
        );
      });
    } on NothingToWrite {
      return false;
    }
  }

  Future<bool> deleteForm(String id) async {
    final DateTime now = _clock.now();
    try {
      return await _writer.writeDomainAndEnqueue<bool>(() async {
        final FieldForm? row = await (_db.select(
          _db.fieldForms,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (row == null) {
          throw EntityNotFoundException(EntityType.fieldForm, id);
        }
        if (row.deletedAt != null) {
          throw const NothingToWrite();
        }
        await (_db.update(_db.fieldForms)..where((t) => t.id.equals(id))).write(
          FieldFormsCompanion(
            deletedAt: Value<DateTime?>(now),
            updatedAt: Value<DateTime>(now),
          ),
        );
        return DomainChange<bool>(
          result: true,
          outbox: OutboxDraft(
            entityType: EntityType.fieldForm,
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

  Future<FieldForm> _requireLive(String id) async {
    final FieldForm? row = await (_db.select(
      _db.fieldForms,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw EntityNotFoundException(EntityType.fieldForm, id);
    }
    if (row.deletedAt != null) {
      throw EntityDeletedException(EntityType.fieldForm, id);
    }
    return row;
  }
}
