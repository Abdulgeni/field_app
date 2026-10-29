import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/scheduler/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_triggers.dart';

void main() {
  late ManualClock clock;
  late ManualScheduler scheduler;
  final DateTime start = DateTime.utc(2026, 10, 28, 8);

  setUp(() {
    clock = ManualClock(start);
    scheduler = ManualScheduler(clock);
  });

  test('tasks run in due order, ties in creation order', () async {
    final List<String> ran = <String>[];
    scheduler
      ..schedule(const Duration(seconds: 5), () => ran.add('c'))
      ..schedule(const Duration(seconds: 1), () => ran.add('a'))
      ..schedule(const Duration(seconds: 1), () => ran.add('b'));
    await scheduler.advance(const Duration(seconds: 10));
    expect(ran, <String>['a', 'b', 'c']);
  });

  test('cancelled task never runs', () async {
    bool ran = false;
    final ScheduledTask task = scheduler.schedule(
      const Duration(seconds: 1),
      () => ran = true,
    );
    task.cancel();
    await scheduler.advance(const Duration(seconds: 5));
    expect(task.isActive, isFalse);
    expect(ran, isFalse);
  });

  test('a task scheduled by another task fires in the same advance', () async {
    final List<DateTime> times = <DateTime>[];
    scheduler.schedule(const Duration(seconds: 2), () {
      times.add(clock.now());
      scheduler.schedule(const Duration(seconds: 3), () {
        times.add(clock.now());
      });
    });
    await scheduler.advance(const Duration(seconds: 10));
    expect(times, <DateTime>[
      start.add(const Duration(seconds: 2)),
      start.add(const Duration(seconds: 5)),
    ]);
  });
}
