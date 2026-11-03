import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/sync/demo/demo_sync_api.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_sync_api.dart';
import '../support/test_env.dart';

PushRequest request(
  String opId,
  String payload, {
  OutboxOpType op = OutboxOpType.update,
}) => PushRequest(
  opId: opId,
  entityType: EntityType.fieldRecord,
  entityId: 'e1',
  opType: op,
  payload: payload,
  baseServerVersion: 1,
  clientTs: DateTime.utc(2026, 10, 28),
  deviceId: 'd',
  userId: 'u',
  appVersion: '1',
);

void main() {
  final now = DateTime.utc(2026, 10, 28, 8);
  late DemoSyncApi api;

  setUp(() {
    api = DemoSyncApi(clock: ManualClock(now), latency: Duration.zero);
  });

  test(
    'a field containing "conflict" is acknowledged with a conflict',
    () async {
      final ack = await api.push(
        request(
          'op-1',
          '{"fields":{"field_1":"Please CONFLICT me","field_2":"fine"}}',
        ),
      ) as PushAck;
      expect(ack.conflicts, hasLength(1));
      expect(ack.conflicts.single.fieldName, 'field_1');
      expect(ack.conflicts.single.remoteValue, 'Changed on another phone');
    },
  );

  test('ordinary payloads and deletes carry no conflicts', () async {
    final plain = await api.push(
      request('op-1', '{"fields":{"field_1":"fine"}}'),
    ) as PushAck;
    final deleted = await api.push(
      request('op-2', '{}', op: OutboxOpType.delete),
    ) as PushAck;
    expect(plain.conflicts, isEmpty);
    expect(deleted.conflicts, isEmpty);
  });

  test('pull returns an empty final page', () async {
    final page = await api.pull(cursor: 'c1');
    expect(page.changes, isEmpty);
    expect(page.hasMore, isFalse);
    expect(page.nextCursor, 'c1');
  });

  test(
    'end-to-end: draining a "conflict" record creates a review item',
    () async {
      final env = TestEnv.create();
      addTearDown(env.dispose);
      final demo = DemoSyncApi(clock: env.clock, latency: Duration.zero);
      final formId = await env.forms.createForm(
        name: 'Demo',
        definitionJson: '{}',
      );
      final recordId = await env.records.createRecord(
        formId: formId,
        fields: {'field_1': 'conflict please'},
      );
      final drainer = OutboxDrainer(
        store: OutboxStore(db: env.db),
        api: demo,
        clock: env.clock,
        random: seededRandom(),
      );
      final summary = await drainer.drain();
      expect(summary.acked, 2);
      final items = await env.db.select(env.db.manualReviewItems).get();
      expect(items, hasLength(1));
      expect(items.single.localValue, '"conflict please"');
      expect(items.single.remoteValue, '"Changed on another phone"');
      final row = await (env.db.select(
        env.db.fieldRecords,
      )..where((t) => t.id.equals(recordId))).getSingle();
      expect(row.dataJson, contains('Changed on another phone'));
    },
  );
}
