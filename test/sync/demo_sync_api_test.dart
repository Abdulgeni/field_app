import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/sync/demo/demo_sync_api.dart';
import 'package:flutter_test/flutter_test.dart';

PushRequest req(String opId, String payload, {String entityId = 'e1'}) =>
    PushRequest(
      opId: opId,
      entityType: EntityType.fieldRecord,
      entityId: entityId,
      opType: OutboxOpType.create,
      payload: payload,
      baseServerVersion: null,
      clientTs: DateTime.utc(2026, 10, 28),
      deviceId: 'd',
      userId: 'u',
      appVersion: '1',
    );

void main() {
  late DemoSyncApi api;
  setUp(() {
    api = DemoSyncApi(
      clock: ManualClock(DateTime.utc(2026, 10, 28, 8)),
      latency: Duration.zero,
    );
  });

  test('ordinary ops → ack with increasing versions', () async {
    final a = await api.push(req('op-1', '{"x":1}')) as PushAck;
    final b = await api.push(req('op-2', '{"x":2}')) as PushAck;
    final c = await api.push(req('op-3', '{"x":3}', entityId: 'e2')) as PushAck;
    expect(a.serverVersion, 1);
    expect(b.serverVersion, 2);
    expect(c.serverVersion, 1);
  });

  test('repeated opId → original ack, applied once', () async {
    final PushAck first = await api.push(req('op-1', '{"x":1}')) as PushAck;
    final PushAck again = await api.push(req('op-1', '{"x":1}')) as PushAck;
    final PushAck next = await api.push(req('op-2', '{"x":2}')) as PushAck;
    expect(again.serverVersion, first.serverVersion);
    expect(next.serverVersion, 2);
  });

  test('"reject" → 422 with reason', () async {
    final outcome = await api.push(req('op-1', '{"name":"REJECT me"}'));
    expect(outcome, isA<PushRejected>());
    expect((outcome as PushRejected).statusCode, 422);
    expect(outcome.reason, isNotEmpty);
  });

  test('"later" → 503 once per op then ack', () async {
    final first = await api.push(req('op-1', '{"name":"later"}'));
    final second = await api.push(req('op-1', '{"name":"later"}'));
    expect(first, isA<PushRetryLater>());
    expect((first as PushRetryLater).retryAfter, const Duration(seconds: 5));
    expect(second, isA<PushAck>());
  });

  test('demo probe always reachable', () async {
    expect(await const DemoReachabilityProbe().ping(), isTrue);
  });
}
