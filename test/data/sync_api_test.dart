import 'package:field_app/data/remote/sync_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('4xx other than 408/429 permanent', () {
    for (final int c in <int>[400, 401, 403, 404, 409, 410, 422, 499]) {
      expect(classifyFailure(c), isA<PushRejected>());
    }
  });
  test('408, 429, 5xx retryable with Retry-After', () {
    for (final int c in <int>[408, 429, 500, 503, 504, 599]) {
      final PushOutcome o = classifyFailure(
        c,
        retryAfter: const Duration(seconds: 30),
      );
      expect(o, isA<PushRetryLater>());
      expect((o as PushRetryLater).retryAfter, const Duration(seconds: 30));
    }
  });
  test('2xx not a failure', () {
    expect(() => classifyFailure(200), throwsArgumentError);
  });
}
