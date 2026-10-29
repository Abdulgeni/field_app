import 'dart:async';

import 'package:field_app/core/logging/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';

void main() {
  const String opId = '0190a1b2-7c3d-7e4f-8a5b-6c7d8e9f0a1b';
  final List<String> lines = <String>[];
  late StreamSubscription<LogRecord> subscription;

  setUp(() {
    lines.clear();
    subscription = AppLogging.install(level: Level.ALL, sink: lines.add);
  });

  tearDown(() => subscription.cancel());

  test('AppLogger redacts payloads and non-allow-listed fields', () {
    AppLogger('sync').info(
      'push failed notes=hello payload={"name":"Alice"}',
      fields: <String, Object?>{
        'opId': opId,
        'attemptCount': 2,
        'name': 'Alice Smith',
      },
    );
    expect(lines, hasLength(1));
    expect(lines.single, isNot(contains('Alice')));
    expect(lines.single, isNot(contains('hello')));
    expect(lines.single, contains('opId=$opId'));
    expect(lines.single, contains('attemptCount=2'));
  });

  test('AppLogger redacts errors', () {
    AppLogger('sync')
        .severe('boom', error: Exception('failed for bob@example.com'));
    expect(lines, hasLength(1));
    expect(lines.single, isNot(contains('bob@')));
  });

  test('a raw Logger is still redacted by the sink', () {
    Logger('raw').info('contact alice@example.com');
    expect(lines, hasLength(1));
    expect(lines.single, isNot(contains('alice@')));
  });

  test('records below the configured level are not emitted', () async {
    await subscription.cancel();
    subscription = AppLogging.install(level: Level.WARNING, sink: lines.add);
    AppLogger('sync').info('quiet');
    AppLogger('sync').warning('loud');
    expect(lines, hasLength(1));
    expect(lines.single, contains('loud'));
  });
}
