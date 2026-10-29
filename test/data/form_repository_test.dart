import 'dart:convert';

import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/repositories/repository_exceptions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_env.dart';

void main() {
  late TestEnv env;
  setUp(() => env = TestEnv.create());
  tearDown(() => env.dispose());

  Future<FieldForm> readForm(String id) {
    return (env.db.select(
      env.db.fieldForms,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  test('createForm stores the form and queues a create', () async {
    final String id = await env.forms.createForm(
      name: '  Survey  ',
      definitionJson: '{"fields":[]}',
    );
    final FieldForm row = await readForm(id);
    final OutboxOp op = (await env.outbox()).single;
    expect(row.name, 'Survey');
    expect(op.opType, OutboxOpType.create);
    expect(op.entityType, EntityType.fieldForm);
    final Map<String, Object?> payload =
        jsonDecode(op.payload) as Map<String, Object?>;
    expect(payload['name'], 'Survey');
    expect(payload['definitionVersion'], 1);
  });

  test('empty name rejected, nothing written', () async {
    expect(
      () => env.forms.createForm(name: '   ', definitionJson: '{}'),
      throwsArgumentError,
    );
    expect(await env.db.select(env.db.fieldForms).get(), isEmpty);
  });

  test('invalid definition rejected, nothing written', () async {
    expect(
      () => env.forms.createForm(name: 'Survey', definitionJson: '[1]'),
      throwsFormatException,
    );
    expect(await env.db.select(env.db.fieldForms).get(), isEmpty);
  });

  test('updateForm queues only changed field', () async {
    final String id = await env.forms.createForm(
      name: 'Survey',
      definitionJson: '{"a":1}',
    );
    final bool changed = await env.forms.updateForm(
      id,
      name: 'Survey v2',
      definitionJson: '{"a":1}',
    );
    final OutboxOp op = (await env.outbox()).last;
    expect(changed, isTrue);
    expect((await readForm(id)).name, 'Survey v2');
    final Map<String, Object?> payload =
        jsonDecode(op.payload) as Map<String, Object?>;
    expect(payload.keys, contains('name'));
    expect(payload.keys, isNot(contains('definition')));
  });

  test('updateForm identical values returns false, queues nothing', () async {
    final String id = await env.forms.createForm(
      name: 'Survey',
      definitionJson: '{"a":1,"b":2}',
    );
    final bool changed = await env.forms.updateForm(
      id,
      name: 'Survey',
      definitionJson: '{"b":2,"a":1}',
    );
    expect(changed, isFalse);
    expect(await env.outbox(), hasLength(1));
  });

  test('deleteForm tombstones, hides, queues delete, rejects edits', () async {
    final String id = await env.forms.createForm(
      name: 'Survey',
      definitionJson: '{}',
    );
    final bool deleted = await env.forms.deleteForm(id);
    expect(deleted, isTrue);
    expect((await readForm(id)).deletedAt, env.clock.now());
    expect(await env.forms.watchForms().first, isEmpty);
    expect((await env.outbox()).last.opType, OutboxOpType.delete);
    await expectLater(
      env.forms.updateForm(id, name: 'Back'),
      throwsA(isA<EntityDeletedException>()),
    );
    expect(await env.forms.deleteForm(id), isFalse);
  });
}
