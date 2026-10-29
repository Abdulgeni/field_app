import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:field_app/data/remote/sync_api.dart';
import 'package:flutter_test/flutter_test.dart';

enum FakeBehavior {
  ok,
  timeoutBeforeApply,
  timeoutAfterApply,
  hangAfterApply,
  reject,
  retryLater,
}

final class FakeStep {
  const FakeStep._(
    this.behavior, {
    this.statusCode = 0,
    this.reason = '',
    this.retryAfter,
  });
  const FakeStep.ok() : this._(FakeBehavior.ok);
  const FakeStep.timeoutBeforeApply() : this._(FakeBehavior.timeoutBeforeApply);
  const FakeStep.timeoutAfterApply() : this._(FakeBehavior.timeoutAfterApply);
  const FakeStep.hangAfterApply() : this._(FakeBehavior.hangAfterApply);
  const FakeStep.reject(int c, {String reason = ''})
    : this._(FakeBehavior.reject, statusCode: c, reason: reason);
  const FakeStep.retryLater(int c, {Duration? retryAfter})
    : this._(FakeBehavior.retryLater, statusCode: c, retryAfter: retryAfter);
  final FakeBehavior behavior;
  final int statusCode;
  final String reason;
  final Duration? retryAfter;
}

final class FakeServer implements SyncApi {
  final Queue<FakeStep> script = Queue<FakeStep>();
  final List<String> pushLog = <String>[];
  final Map<String, PushAck> applied = <String, PushAck>{};
  final List<PushRequest> appliedRequests = <PushRequest>[];
  Completer<void>? gate;
  int maxConcurrent = 0;
  final Map<String, int> _versions = <String, int>{};
  final Completer<void> _hang = Completer<void>();
  final DateTime _epoch = DateTime.utc(2026, 10, 28, 12);
  int _concurrent = 0;

  int get appliedCount => applied.length;
  int pushCountFor(String opId) => pushLog.where((s) => s == opId).length;

  @override
  Future<PushOutcome> push(PushRequest r) async {
    pushLog.add(r.opId);
    _concurrent++;
    if (_concurrent > maxConcurrent) maxConcurrent = _concurrent;
    try {
      final Completer<void>? pending = gate;
      if (pending != null) await pending.future;
      final FakeStep step = script.isEmpty
          ? const FakeStep.ok()
          : script.removeFirst();
      switch (step.behavior) {
        case FakeBehavior.ok:
          return _apply(r);
        case FakeBehavior.timeoutBeforeApply:
          throw TimeoutException('scripted');
        case FakeBehavior.timeoutAfterApply:
          _apply(r);
          throw TimeoutException('scripted');
        case FakeBehavior.hangAfterApply:
          _apply(r);
          await _hang.future;
          return _apply(r);
        case FakeBehavior.reject:
          return classifyFailure(step.statusCode, reason: step.reason);
        case FakeBehavior.retryLater:
          return classifyFailure(step.statusCode, retryAfter: step.retryAfter);
      }
    } finally {
      _concurrent--;
    }
  }

  PushAck _apply(PushRequest r) {
    final PushAck? existing = applied[r.opId];
    if (existing != null) return existing;
    final int version = (_versions[r.entityId] ?? 0) + 1;
    _versions[r.entityId] = version;
    final PushAck ack = PushAck(
      serverVersion: version,
      serverTs: _epoch.add(Duration(seconds: applied.length + 1)),
    );
    applied[r.opId] = ack;
    appliedRequests.add(r);
    return ack;
  }
}

Future<void> pumpUntil(bool Function() cond, {int maxTurns = 200}) async {
  for (int i = 0; i < maxTurns; i++) {
    if (cond()) return;
    await pumpEventQueue();
  }
  throw StateError('condition not reached after $maxTurns turns');
}

Random seededRandom([int seed = 7]) => Random(seed);
