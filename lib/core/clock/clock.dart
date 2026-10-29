abstract interface class Clock {
  DateTime now();
}

final class SystemClock implements Clock {
  const SystemClock();
  @override
  DateTime now() => DateTime.now().toUtc();
}

final class ManualClock implements Clock {
  ManualClock(DateTime start) : _now = start.toUtc();
  DateTime _now;
  @override
  DateTime now() => _now;
  void advance(Duration duration) {
    if (duration.isNegative) {
      throw ArgumentError.value(duration, 'duration', 'must not be negative');
    }
    _now = _now.add(duration);
  }

  void set(DateTime instant) => _now = instant.toUtc();
}

typedef FixedClock = ManualClock;
