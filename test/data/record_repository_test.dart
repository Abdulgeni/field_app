import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/repositories/repository_exceptions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late String formId;
  setUp(() async {
    env = TestEnv.create();
    formId = await env.forms.createForm(name: 'Survey', definitionJson: '{}');
  });
  tearDown(() => env.dispose());

  Future<FieldRecord> readRecord(String id) {
    return (env.db.select(
      env.db.fieldRecords,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  test('createRecord stores data and queues create', () async {
    final String id = await env.records.createRecord(
      formId: formId,
      fields: <String, Object?>{'name': 'Ann', 'age': 30},
    );
    final FieldRecord row = await readRecord(id);
    final OutboxOp op = (await env.outbox()).last;
    final Map<String, Object?> data =
        jsonDecode(row.dataJson) as Map<String, Object?>;
    final Map<String, Object?> payload =
        jsonDecode(op.payload) as Map<String, Object?>;
    expect(data, <String, Object?>{'name': 'Ann', 'age': 30});
    expect(op.opType, OutboxOpType.create);
    expect(op.entityType, EntityType.fieldRecord);
    expect(payload['formId'], formId);
  });

  test('updateRecord queues only changed fields and merges', () async {
    final String id = await env.records.createRecord(
      formId: formId,
      fields: <String, Object?>{'name': 'Ann', 'age': 30},
    );
    env.clock.advance(const Duration(minutes: 1));
    final bool changed = await env.records.updateRecord(id, <String, Object?>{
      'name': 'Ann',
      'age': 31,
    });
    final FieldRecord row = await readRecord(id);
    final OutboxOp op = (await env.outbox()).last;
    final Map<String, Object?> data =
        jsonDecode(row.dataJson) as Map<String, Object?>;
    final Map<String, Object?> payload =
        jsonDecode(op.payload) as Map<String, Object?>;
    expect(changed, isTrue);
    expect(data['age'], 31);
    expect((payload['fields'] as Map<String, Object?>)['age'], 31);
    expect(
      (payload['fields'] as Map<String, Object?>).containsKey('name'),
      isFalse,
    );
  });

  test('updateRecord bases op on last acked server version', () async {
    final String id = await env.records.createRecord(
      formId: formId,
      fields: <String, Object?>{'name': 'Ann'},
    );
    await (env.db.update(env.db.fieldRecords)..where((t) => t.id.equals(id)))
        .write(const FieldRecordsCompanion(serverVersion: Value<int?>(3)));
    await env.records.updateRecord(id, <String, Object?>{'name': 'Bo'});
    expect((await env.outbox()).last.baseServerVersion, 3);
  });

  test('updateRecord identical returns false, queues nothing', () async {
    final String id = await env.records.createRecord(
      formId: formId,
      fields: <String, Object?>{'name': 'Ann'},
    );
    final int before = (await env.outbox()).length;
    final bool changed = await env.records.updateRecord(id, <String, Object?>{
      'name': 'Ann',
    });
    expect(changed, isFalse);
    expect((await env.outbox()).length, before);
  });

  test('editing deleted record rejected, no resurrection', () async {
    final String id = await env.records.createRecord(
      formId: formId,
      fields: <String, Object?>{'name': 'Ann'},
    );
    await env.records.deleteRecord(id);
    final int before = (await env.outbox()).length;
    await expectLater(
      env.records.updateRecord(id, <String, Object?>{'name': 'Bo'}),
      throwsA(isA<EntityDeletedException>()),
    );
    final FieldRecord row = await readRecord(id);
    expect(row.deletedAt, isNotNull);
    expect((await env.outbox()).length, before);
  });

  test('deleteRecord twice is a no-op', () async {
    final String id = await env.records.createRecord(
      formId: formId,
      fields: <String, Object?>{'name': 'Ann'},
    );
    final bool first = await env.records.deleteRecord(id);
    final bool second = await env.records.deleteRecord(id);
    expect(first, isTrue);
    expect(second, isFalse);
  });

  test('createRecord under deleted form rejected', () async {
    await env.forms.deleteForm(formId);
    await expectLater(
      env.records.createRecord(formId: formId, fields: <String, Object?>{}),
      throwsA(isA<EntityDeletedException>()),
    );
  });

  test('createRecord under unknown form rejected', () async {
    await expectLater(
      env.records.createRecord(formId: 'nope', fields: <String, Object?>{}),
      throwsA(isA<EntityNotFoundException>()),
    );
  });
}
