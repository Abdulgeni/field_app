import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/sync/outbox_retry.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late OutboxStore store;
  late OutboxRetry retry;

  setUp(() {
    env = TestEnv.create();
    store = OutboxStore(db: env.db);
    retry = OutboxRetry(db: env.db);
  });
  tearDown(() => env.dispose());

  Future<String> newForm() =>
      env.forms.createForm(name: 'S', definitionJson: '{}');
  Future<String> newRecord(String formId) => env.records.createRecord(
    formId: formId,
    fields: <String, Object?>{'name': 'Ann'},
  );

  test('dead op → pending with attempts and error cleared', () async {
    final String f = await newForm();
    final String r = await newRecord(f);
    final OutboxOp op = (await env.outbox()).last;
    await store.markInflight(op);
    await store.deadLetter(op, 'HTTP 422');
    final int count = await retry.retryEntity(EntityType.fieldRecord, r);
    final OutboxOp row = (await env.outbox()).last;
    expect(count, 1);
    expect(row.status, OutboxStatus.pending);
    expect(row.attemptCount, 0);
    expect(row.lastError, isNull);
    expect(row.nextAttemptAt, isNull);
    expect(row.seq, op.seq);
  });

  test('pending op waiting for retry time becomes due now', () async {
    final String f = await newForm();
    final String r = await newRecord(f);
    final OutboxOp op = (await env.outbox()).last;
    await store.scheduleRetry(
      op,
      nextAttemptAt: env.clock.now().add(const Duration(minutes: 5)),
      reason: 'HTTP 503',
    );
    await retry.retryEntity(EntityType.fieldRecord, r);
    final OutboxOp row = (await env.outbox()).last;
    expect(row.status, OutboxStatus.pending);
    expect(row.nextAttemptAt, isNull);
    expect(row.lastError, isNull);
  });

  test('inflight op left alone', () async {
    final String f = await newForm();
    final String r = await newRecord(f);
    final OutboxOp op = (await env.outbox()).last;
    await store.markInflight(op);
    final int count = await retry.retryEntity(EntityType.fieldRecord, r);
    final OutboxOp row = (await env.outbox()).last;
    expect(count, 0);
    expect(row.status, OutboxStatus.inflight);
    expect(row.attemptCount, 1);
  });

  test('other records and entity types untouched', () async {
    final String f = await newForm();
    final String mine = await newRecord(f);
    await newRecord(f);
    for (final OutboxOp op in await env.outbox()) {
      await store.deadLetter(op, 'poison');
    }
    final int count = await retry.retryEntity(EntityType.fieldRecord, mine);
    final List<OutboxOp> rows = await env.outbox();
    expect(count, 1);
    for (final OutboxOp row in rows) {
      final bool isMine =
          row.entityType == EntityType.fieldRecord && row.entityId == mine;
      expect(row.status, isMine ? OutboxStatus.pending : OutboxStatus.dead);
    }
  });

  test('retrying an entity with nothing queued resets zero', () async {
    expect(await retry.retryEntity(EntityType.fieldRecord, 'nope'), 0);
  });
}
