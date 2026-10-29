import 'dart:async';

abstract interface class ScheduledTask {
  bool get isActive;
  void cancel();
}

abstract interface class Scheduler {
  ScheduledTask schedule(Duration delay, void Function() action);
}

final class SystemScheduler implements Scheduler {
  const SystemScheduler();

  @override
  ScheduledTask schedule(Duration delay, void Function() action) {
    return _TimerTask(Timer(delay, action));
  }
}

final class _TimerTask implements ScheduledTask {
  _TimerTask(this._timer);
  final Timer _timer;
  @override
  bool get isActive => _timer.isActive;
  @override
  void cancel() => _timer.cancel();
}
