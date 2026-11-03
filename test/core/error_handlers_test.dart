import 'dart:async';
import 'dart:ui';

import 'package:field_app/core/errors/error_handlers.dart';
import 'package:field_app/core/logging/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';

void main() {
  late List<String> lines;
  late StreamSubscription<LogRecord> logs;

  setUp(() {
    lines = <String>[];
    logs = AppLogging.install(level: Level.ALL, sink: lines.add);
  });
  tearDown(() => logs.cancel());

  test('a framework error is logged by type only, never its message', () {
    handleFlutterError(
      FlutterErrorDetails(exception: StateError('CANARY-ERR Zelalem')),
      AppLogger('app'),
    );
    final String text = lines.join('\n');
    expect(text, contains('flutter error: StateError'));
    expect(text.toLowerCase(), isNot(contains('canary')));
    expect(text.toLowerCase(), isNot(contains('zelalem')));
  });

  test('an uncaught async error is logged by type only and reported as '
      'handled', () {
    final bool handled = handlePlatformError(
      const FormatException('CANARY-FORMAT Zelalem'),
      StackTrace.current,
      AppLogger('app'),
    );
    final String text = lines.join('\n');
    expect(handled, isTrue);
    expect(text, contains('uncaught error: FormatException'));
    expect(text.toLowerCase(), isNot(contains('canary')));
    expect(text.toLowerCase(), isNot(contains('zelalem')));
  });

  test('installErrorHandlers wires both global hooks to the logger', () {
    final FlutterExceptionHandler? oldFlutter = FlutterError.onError;
    final ErrorCallback? oldPlatform = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = oldFlutter;
      PlatformDispatcher.instance.onError = oldPlatform;
    });

    installErrorHandlers(logger: AppLogger('app'));
    FlutterError.onError?.call(
      FlutterErrorDetails(exception: ArgumentError('CANARY-ARG Zelalem')),
    );
    final bool? handled = PlatformDispatcher.instance.onError?.call(
      StateError('x'),
      StackTrace.current,
    );

    expect(handled, isTrue);
    final String text = lines.join('\n');
    expect(text, contains('flutter error: ArgumentError'));
    expect(text, contains('uncaught error: StateError'));
    expect(text.toLowerCase(), isNot(contains('canary')));
  });
}
