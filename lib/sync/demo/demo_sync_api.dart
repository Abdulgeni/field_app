// ignore_for_file: prefer_initializing_formals
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/pull_api.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/domain/json_fields.dart';
import 'package:field_app/sync/triggers/reachability_probe.dart';

/// In-app stand-in server for debug demos. Never use in release builds.
///
/// Payload text "reject" -> 422. Text "later" -> one 503 then success.
/// Text "conflict" -> ack with a same-field conflict. Pull returns an
/// empty page.
final class DemoSyncApi implements SyncApi, PullApi {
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
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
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
    final PushAck ack = PushAck(
      serverVersion: version,
      serverTs: _clock.now(),
      conflicts: _conflictsFor(request),
    );
    _applied[request.opId] = ack;
    return ack;
  }

  @override
  Future<PullPage> pull({String? cursor, int limit = 100}) async {
    return PullPage(
      changes: const <RemoteChange>[],
      nextCursor: cursor,
      hasMore: false,
    );
  }

  List<FieldConflict> _conflictsFor(PushRequest request) {
    if (request.opType == OutboxOpType.delete) {
      return const <FieldConflict>[];
    }
    final Map<String, Object?> payload;
    try {
      payload = decodeJsonObject(request.payload);
    } on FormatException {
      return const <FieldConflict>[];
    }
    final Object? fields = payload['fields'];
    if (fields is! Map<Object?, Object?>) {
      return const <FieldConflict>[];
    }
    return <FieldConflict>[
      for (final MapEntry<Object?, Object?> entry in fields.entries)
        if (entry.key is String &&
            entry.value is String &&
            (entry.value as String).toLowerCase().contains('conflict'))
          FieldConflict(
            fieldName: entry.key as String,
            remoteValue: 'Changed on another phone',
            remoteServerTs: _clock.now().subtract(const Duration(minutes: 2)),
            remoteDeviceId: 'demo-phone-2',
            remoteUserId: 'sam',
          ),
    ];
  }
}

/// A probe that always reports the demo server as reachable.
final class DemoReachabilityProbe implements ReachabilityProbe {
  const DemoReachabilityProbe();

  @override
  Future<bool> ping() async => true;
}
