/// Source of "now" for all domain and sync code.
///
/// Exists because backoff, ordering and expiry must be deterministic
/// under test, and because the device clock must never influence conflict
/// resolution. Domain and sync code takes a [Clock]; only [SystemClock]
/// calls `DateTime.now()`, and a test enforces that.
abstract interface class Clock {
  /// The current instant, always in UTC.
  DateTime now();
}

/// Production [Clock] backed by the device clock.
final class SystemClock implements Clock {
  /// Creates the production clock.
  const SystemClock();
  @override
  DateTime now() => DateTime.now().toUtc();
}

/// A [Clock] that only advances when told to. Used in tests.
final class ManualClock implements Clock {
  /// Creates a clock frozen at [start], converted to UTC.
  ManualClock(DateTime start) : _now = start.toUtc();
  DateTime _now;
  @override
  DateTime now() => _now;

  /// Moves time forward by [duration]. Negative durations are rejected.
  void advance(Duration duration) {
    if (duration.isNegative) {
      throw ArgumentError.value(duration, 'duration', 'must not be negative');
    }
    _now = _now.add(duration);
  }

  /// Jumps to [instant], converted to UTC. May move backwards.
  void set(DateTime instant) => _now = instant.toUtc();
}

/// Alias kept for callers that prefer "Fixed" over "Manual".
typedef FixedClock = ManualClock;
