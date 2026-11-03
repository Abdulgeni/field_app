import 'package:field_app/data/remote/media_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('4xx other than 408/429 are permanent rejections', () {
    for (final int code in <int>[400, 403, 413, 415, 422]) {
      final MediaOutcome outcome = classifyMediaFailure(code, reason: 'no');
      expect(outcome, isA<MediaRejected>(), reason: 'HTTP $code');
      expect((outcome as MediaRejected).statusCode, code);
      expect(outcome.reason, 'no');
    }
  });

  test('408, 429 and 5xx are retryable and carry Retry-After', () {
    for (final int code in <int>[408, 429, 500, 503]) {
      final MediaOutcome outcome = classifyMediaFailure(
        code,
        retryAfter: const Duration(seconds: 20),
      );
      expect(outcome, isA<MediaRetryLater>(), reason: 'HTTP $code');
      expect(
        (outcome as MediaRetryLater).retryAfter,
        const Duration(seconds: 20),
      );
      expect(outcome.statusCode, code);
    }
  });

  test('a 2xx status is not a failure', () {
    expect(() => classifyMediaFailure(200), throwsArgumentError);
  });
}
