import 'dart:math';

final class BackoffPolicy {
  const BackoffPolicy({
    this.baseDelay = const Duration(seconds: 2),
    this.maxDelay = const Duration(minutes: 5),
    this.maxRetryAfter = const Duration(hours: 1),
  });
  final Duration baseDelay;
  final Duration maxDelay;
  final Duration maxRetryAfter;
}

Duration computeBackoff({
  required int attemptCount,
  required BackoffPolicy policy,
  required Random random,
  Duration? retryAfter,
}) {
  if (policy.baseDelay <= Duration.zero ||
      policy.maxDelay < policy.baseDelay ||
      policy.maxRetryAfter < Duration.zero) {
    throw ArgumentError.value(policy, 'policy', 'invalid backoff policy');
  }
  final int attempt = attemptCount < 1 ? 1 : attemptCount;
  final int exponent = attempt - 1 > 30 ? 30 : attempt - 1;
  final int rawMs = policy.baseDelay.inMilliseconds * (1 << exponent);
  final int capMs = policy.maxDelay.inMilliseconds;
  final int ceilingMs = rawMs > capMs ? capMs : rawMs;
  final int halfMs = ceilingMs ~/ 2;
  final int delayMs = halfMs + random.nextInt(ceilingMs - halfMs + 1);
  Duration delay = Duration(milliseconds: delayMs);
  if (retryAfter != null) {
    Duration hint = retryAfter;
    if (hint.isNegative) hint = Duration.zero;
    if (hint > policy.maxRetryAfter) hint = policy.maxRetryAfter;
    if (hint > delay) delay = hint;
  }
  return delay;
}
