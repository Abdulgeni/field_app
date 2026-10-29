import 'dart:async';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:field_app/sync/triggers/outbox_signals.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late int signals;
  late StreamSubscription<void> sub;

  setUp(() async {
    env = TestEnv.create();
    signals = 0;
    sub = outboxInsertSignals(env.db).listen((_) => signals++);
    await pumpEventQueue();
  });
  tearDown(() async {
    await sub.cancel();
    await env.dispose();
  });

  Future<String> newForm() =>
      env.forms.createForm(name: 'S', definitionJson: '{}');

  test('write emits a signal', () async {
    await newForm();
    await pumpEventQueue();
    expect(signals, greaterThanOrEqualTo(1));
  });

  test('drain updates and deletes do not emit', () async {
    await newForm();
    await pumpEventQueue();
    final OutboxStore store = OutboxStore(db: env.db);
    final OutboxOp op = (await env.outbox()).single;
    final int before = signals;
    await store.markInflight(op);
    await store.scheduleRetry(op,
        nextAttemptAt: env.clock.now(), reason: 'r');
    await store.deadLetter(op, 'poison');
    await (env.db.delete(env.db.outboxOps)
          ..where((t) => t.seq.equals(op.seq))).go();
    await pumpEventQueue();
    expect(signals, before);
  });

  test('outboxHasPendingWork correctly tracks pending', () async {
    expect(await outboxHasPendingWork(env.db), isFalse);
    await newForm();
    expect(await outboxHasPendingWork(env.db), isTrue);
  });
}
