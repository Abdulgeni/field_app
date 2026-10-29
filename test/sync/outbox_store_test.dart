import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late OutboxStore store;
  final DateTime serverTs = DateTime.utc(2026, 10, 28, 12, 0, 5);

  setUp(() {
    env = TestEnv.create();
    store = OutboxStore(db: env.db);
  });
  tearDown(() => env.dispose());

  Future<List<OutboxOp>> seed() async {
    final String f = await env.forms.createForm(
      name: 'S',
      definitionJson: '{}',
    );
    final String r = await env.records.createRecord(
      formId: f,
      fields: <String, Object?>{'name': 'Ann'},
    );
    await env.records.updateRecord(r, <String, Object?>{'name': 'Bo'});
    await env.records.updateRecord(r, <String, Object?>{'name': 'Cy'});
    return env.outbox();
  }

  test('recoverInflight resets only inflight', () async {
    final List<OutboxOp> ops = await seed();
    await store.markInflight(ops[0]);
    await store.deadLetter(ops[1], 'poison');
    final int n = await store.recoverInflight();
    expect(n, 1);
    final List<OutboxStatus> s = (await env.outbox())
        .map((OutboxOp o) => o.status)
        .toList();
    expect(s[0], OutboxStatus.pending);
    expect(s[1], OutboxStatus.dead);
  });

  test('markInflight claims once and counts attempt', () async {
    final List<OutboxOp> ops = await seed();
    final bool a = await store.markInflight(ops[0]);
    final bool b = await store.markInflight(ops[0]);
    expect(a, isTrue);
    expect(b, isFalse);
    expect((await env.outbox()).first.attemptCount, 1);
  });

  test('applyAck deletes row, stores version, rebases later ops', () async {
    final List<OutboxOp> ops = await seed();
    await store.applyAck(ops[1], PushAck(serverVersion: 5, serverTs: serverTs));
    final List<OutboxOp> left = await env.outbox();
    expect(left.map((OutboxOp o) => o.seq).toList(), <int>[
      ops[0].seq,
      ops[2].seq,
      ops[3].seq,
    ]);
    expect(left[1].baseServerVersion, 5);
    expect(left[2].baseServerVersion, 5);
  });

  test('applyAck never lowers existing version', () async {
    final List<OutboxOp> ops = await seed();
    await store.applyAck(ops[1], PushAck(serverVersion: 5, serverTs: serverTs));
    await store.applyAck(ops[2], PushAck(serverVersion: 3, serverTs: serverTs));
    final List<OutboxOp> left = await env.outbox();
    expect(left.last.baseServerVersion, 5);
  });

  test(
    'scheduleRetry clips long reason; deadLetter nulls nextAttemptAt',
    () async {
      final List<OutboxOp> ops = await seed();
      await store.scheduleRetry(
        ops[0],
        nextAttemptAt: DateTime.utc(2026, 10, 28, 9),
        reason: 'x' * 500,
      );
      await store.deadLetter(ops[1], 'HTTP 422');
      final List<OutboxOp> rows = await env.outbox();
      expect(rows[0].lastError?.length, OutboxStore.maxReasonLength);
      expect(rows[1].status, OutboxStatus.dead);
      expect(rows[1].nextAttemptAt, isNull);
    },
  );
}
