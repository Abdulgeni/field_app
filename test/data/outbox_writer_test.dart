import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/repositories/write_domain_and_enqueue.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  setUp(() => env = TestEnv.create());
  tearDown(() => env.dispose());

  Future<int> formCount() async =>
      (await env.db.select(env.db.fieldForms).get()).length;

  test('write commits domain row and outbox row together', () async {
    final String id = await env.forms.createForm(
      name: 'Survey',
      definitionJson: '{"fields":[]}',
    );
    final List<OutboxOp> ops = await env.outbox();
    expect(await formCount(), 1);
    expect(ops, hasLength(1));
    expect(ops.single.entityId, id);
    expect(ops.single.entityType, EntityType.fieldForm);
    expect(ops.single.opType, OutboxOpType.create);
    expect(ops.single.status, OutboxStatus.pending);
  });

  test('atomicity: duplicate opId rolls back domain write', () async {
    await env.dispose();
    env = TestEnv.create(
      ids: ScriptedIdGenerator(<String>['form-1', 'op-dup']),
    );
    await env.db
        .into(env.db.outboxOps)
        .insert(
          OutboxOpsCompanion.insert(
            opId: 'op-dup',
            entityType: EntityType.fieldForm,
            entityId: 'other',
            opType: OutboxOpType.create,
            payload: '{}',
            clientTs: env.clock.now(),
            deviceId: 'd',
            userId: 'u',
            appVersion: '1',
          ),
        );
    await expectLater(
      env.forms.createForm(name: 'Survey', definitionJson: '{}'),
      throwsA(anything),
    );
    expect(await formCount(), 0);
    expect(await env.outbox(), hasLength(1));
  });

  test(
    'atomicity: trigger-forced outbox failure rolls back domain write',
    () async {
      await env.db.customStatement(
        "CREATE TRIGGER fail_outbox BEFORE INSERT ON outbox_ops "
        "BEGIN SELECT RAISE(ABORT, 'forced'); END;",
      );
      await expectLater(
        env.forms.createForm(name: 'Survey', definitionJson: '{}'),
        throwsA(anything),
      );
      expect(await formCount(), 0);
      expect(await env.outbox(), isEmpty);
    },
  );

  test(
    'atomicity: domain failure after partial write leaves nothing',
    () async {
      await expectLater(
        env.writer.writeDomainAndEnqueue<String>(() async {
          await env.db
              .into(env.db.fieldForms)
              .insert(
                FieldFormsCompanion.insert(
                  id: 'form-x',
                  name: 'Half',
                  definitionJson: '{}',
                  createdAt: env.clock.now(),
                  updatedAt: env.clock.now(),
                ),
              );
          await env.db
              .into(env.db.fieldRecords)
              .insert(
                FieldRecordsCompanion.insert(
                  id: 'rec-x',
                  formId: 'missing',
                  createdAt: env.clock.now(),
                  updatedAt: env.clock.now(),
                ),
              );
          return const DomainChange<String>(
            result: 'x',
            outbox: OutboxDraft(
              entityType: EntityType.fieldForm,
              entityId: 'form-x',
              opType: OutboxOpType.create,
              payload: <String, Object?>{},
            ),
          );
        }),
        throwsA(anything),
      );
      expect(await formCount(), 0);
      expect(await env.outbox(), isEmpty);
    },
  );

  test('NothingToWrite rolls back and queues nothing', () async {
    final String id = await env.forms.createForm(
      name: 'Survey',
      definitionJson: '{}',
    );
    final bool changed = await env.forms.updateForm(id, name: 'Survey');
    expect(changed, isFalse);
    expect(await env.outbox(), hasLength(1));
  });
}
