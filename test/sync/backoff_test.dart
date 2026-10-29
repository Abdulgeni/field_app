import 'dart:math';

import 'package:field_app/sync/backoff.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const BackoffPolicy policy = BackoffPolicy();
  Duration delay(int attempt, int seed, {Duration? retryAfter}) =>
      computeBackoff(
        attemptCount: attempt,
        policy: policy,
        random: Random(seed),
        retryAfter: retryAfter,
      );

  test('first attempt between half and full base', () {
    for (int s = 0; s < 50; s++) {
      final Duration d = delay(1, s);
      expect(d >= const Duration(seconds: 1), isTrue);
      expect(d <= const Duration(seconds: 2), isTrue);
    }
  });
  test('ceiling doubles per attempt', () {
    for (int s = 0; s < 50; s++) {
      final Duration d2 = delay(2, s);
      final Duration d3 = delay(3, s);
      expect(d2 >= const Duration(seconds: 2), isTrue);
      expect(d2 <= const Duration(seconds: 4), isTrue);
      expect(d3 >= const Duration(seconds: 4), isTrue);
      expect(d3 <= const Duration(seconds: 8), isTrue);
    }
  });
  test('never exceeds maxDelay', () {
    for (int s = 0; s < 50; s++) {
      for (final int a in <int>[9, 20, 31, 1000, 1000000]) {
        final Duration d = delay(a, s);
        expect(d <= policy.maxDelay, isTrue);
      }
    }
  });
  test('Retry-After longer wins', () {
    expect(
      delay(1, 1, retryAfter: const Duration(seconds: 90)),
      const Duration(seconds: 90),
    );
  });
  test('Retry-After capped', () {
    expect(
      delay(1, 1, retryAfter: const Duration(hours: 5)),
      policy.maxRetryAfter,
    );
  });
}
