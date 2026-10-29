import 'dart:async';
import 'dart:collection';

import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/scheduler/scheduler.dart';
import 'package:field_app/sync/triggers/connectivity_source.dart';
import 'package:field_app/sync/triggers/reachability_probe.dart';
import 'package:flutter_test/flutter_test.dart';

final class ManualScheduler implements Scheduler {
  ManualScheduler(this.clock);
  final ManualClock clock;
  Future<void> Function()? settle;

  final List<_ManualTask> _tasks = <_ManualTask>[];
  int _order = 0;

  int get pendingCount => _tasks.where((t) => t.isActive).length;

  @override
  ScheduledTask schedule(Duration delay, void Function() action) {
    final Duration safe = delay.isNegative ? Duration.zero : delay;
    final _ManualTask task =
        _ManualTask(due: clock.now().add(safe), order: _order++, action: action);
    _tasks.add(task);
    return task;
  }

  Future<void> advance(Duration by) async {
    final DateTime target = clock.now().add(by);
    while (true) {
      _ManualTask? next;
      for (final _ManualTask t in _tasks) {
        if (!t.isActive || t.due.isAfter(target)) continue;
        if (next == null ||
            t.due.isBefore(next.due) ||
            (t.due == next.due && t.order < next.order)) {
          next = t;
        }
      }
      if (next == null) break;
      if (next.due.isAfter(clock.now())) clock.set(next.due);
      next.fire();
      await pumpEventQueue();
      final Future<void> Function()? waitFor = settle;
      if (waitFor != null) await waitFor();
    }
    clock.set(target);
    _tasks.removeWhere((t) => !t.isActive);
  }
}

final class _ManualTask implements ScheduledTask {
  _ManualTask({
    required this.due,
    required this.order,
    required void Function() action,
  }) : _action = action;

  final DateTime due;
  final int order;
  final void Function() _action;
  bool _active = true;

  @override
  bool get isActive => _active;
  @override
  void cancel() => _active = false;
  void fire() {
    _active = false;
    _action();
  }
}

final class FakeConnectivity implements ConnectivitySource {
  FakeConnectivity({this.link = true});
  bool link;
  final StreamController<bool> _controller =
      StreamController<bool>.broadcast();

  @override
  Future<bool> hasLink() async => link;
  @override
  Stream<bool> get linkChanges => _controller.stream;

  void emit(bool value) {
    link = value;
    _controller.add(value);
  }

  Future<void> close() => _controller.close();
}

final class FakeProbe implements ReachabilityProbe {
  FakeProbe({this.reachable = true});
  bool reachable;
  final Queue<bool> script = Queue<bool>();
  Completer<void>? gate;
  int pingCount = 0;
  int maxConcurrent = 0;
  int _concurrent = 0;

  @override
  Future<bool> ping() async {
    pingCount++;
    _concurrent++;
    if (_concurrent > maxConcurrent) maxConcurrent = _concurrent;
    try {
      final Completer<void>? pending = gate;
      if (pending != null) await pending.future;
      return script.isEmpty ? reachable : script.removeFirst();
    } finally {
      _concurrent--;
    }
  }
}
