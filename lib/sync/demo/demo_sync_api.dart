// ignore_for_file: prefer_initializing_formals
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/sync/triggers/reachability_probe.dart';

/// In-app stand-in server for debug demos. Never use in release builds.
///
/// Payload text "reject" → 422. Text "later" → one 503 with Retry-After
/// 5s per op, then success. Else → ack after [latency].
final class DemoSyncApi implements SyncApi {
  DemoSyncApi({
    required Clock clock,
    this.latency = const Duration(milliseconds: 900),
  }) : _clock = clock;

  final Clock _clock;
  final Duration latency;

  final Map<String, PushAck> _applied = <String, PushAck>{};
  final Map<String, int> _versions = <String, int>{};
  final Set<String> _delayedOnce = <String>{};

  @override
  Future<PushOutcome> push(PushRequest request) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final String text = request.payload.toLowerCase();
    if (text.contains('reject')) {
      return const PushRejected(
        statusCode: 422,
        reason: 'Demo server rejected this record',
      );
    }
    if (text.contains('later') && _delayedOnce.add(request.opId)) {
      return const PushRetryLater(
        statusCode: 503,
        reason: 'Demo server busy',
        retryAfter: Duration(seconds: 5),
      );
    }
    final PushAck? existing = _applied[request.opId];
    if (existing != null) return existing;
    final int version = (_versions[request.entityId] ?? 0) + 1;
    _versions[request.entityId] = version;
    final PushAck ack = PushAck(serverVersion: version, serverTs: _clock.now());
    _applied[request.opId] = ack;
    return ack;
  }
}

final class DemoReachabilityProbe implements ReachabilityProbe {
  const DemoReachabilityProbe();
  @override
  Future<bool> ping() async => true;
}
