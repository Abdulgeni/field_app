import 'dart:async';

/// A scheduled one-shot action that can be cancelled.
abstract interface class ScheduledTask {
  /// Whether the action is still waiting to run.
  bool get isActive;

  /// Cancels the action if it has not run yet.
  void cancel();
}

/// Runs actions after a delay.
///
/// Exists so sync timing can be driven by a fake in tests instead of
/// waiting in real time. Production uses [SystemScheduler].
abstract interface class Scheduler {
  /// Runs [action] once after [delay].
  ScheduledTask schedule(Duration delay, void Function() action);
}

/// Production [Scheduler] backed by [Timer].
final class SystemScheduler implements Scheduler {
  /// Creates the scheduler.
  const SystemScheduler();
  @override
  ScheduledTask schedule(Duration delay, void Function() action) {
    return _TimerTask(Timer(delay, action));
  }
}

class _TimerTask implements ScheduledTask {
  _TimerTask(this._timer);
  final Timer _timer;
  @override
  bool get isActive => _timer.isActive;
  @override
  void cancel() => _timer.cancel();
}
