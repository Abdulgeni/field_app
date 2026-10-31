import 'dart:async';
import 'dart:developer' as developer;

import 'package:field_app/core/logging/redactor.dart';
import 'package:logging/logging.dart';

/// The only logging API the app's code should use.
///
/// Redacts structured fields and messages at the call site; a second
/// pass at the root sink catches anything that slips through.
final class AppLogger {
  AppLogger(String name, {Redactor? redactor})
    : _logger = Logger(name),
      _redactor = redactor ?? Redactor();

  final Logger _logger;
  final Redactor _redactor;

  Redactor get redactor => _redactor;

  void debug(
    String message, {
    Map<String, Object?> fields = const <String, Object?>{},
  }) => _log(Level.FINE, message, fields, null, null);

  void info(
    String message, {
    Map<String, Object?> fields = const <String, Object?>{},
  }) => _log(Level.INFO, message, fields, null, null);

  void warning(
    String message, {
    Map<String, Object?> fields = const <String, Object?>{},
    Object? error,
    StackTrace? stackTrace,
  }) => _log(Level.WARNING, message, fields, error, stackTrace);

  void severe(
    String message, {
    Map<String, Object?> fields = const <String, Object?>{},
    Object? error,
    StackTrace? stackTrace,
  }) => _log(Level.SEVERE, message, fields, error, stackTrace);

  void _log(
    Level level,
    String message,
    Map<String, Object?> fields,
    Object? error,
    StackTrace? stackTrace,
  ) {
    if (!_logger.isLoggable(level)) return;
    final StringBuffer line = StringBuffer(_redactor.redact(message));
    _redactor.redactFields(fields).forEach((String key, Object? value) {
      line.write(' $key=$value');
    });
    _logger.log(
      level,
      line.toString(),
      error == null ? null : _redactor.redact(error.toString()),
      stackTrace,
    );
  }
}

/// One-time logging setup: level, single sink, final redaction pass.
///
/// Exists so there is exactly one place where log records leave the
/// process, which makes the 'no PII in logs' rule auditable.
abstract final class AppLogging {
  static StreamSubscription<LogRecord> install({
    Level level = Level.INFO,
    Redactor? redactor,
    void Function(String line)? sink,
  }) {
    final Redactor r = redactor ?? Redactor();
    Logger.root.level = level;
    final void Function(String line) write = sink ?? _defaultSink;
    return Logger.root.onRecord.listen((LogRecord record) {
      final StringBuffer raw = StringBuffer(
        '${record.level.name} ${record.loggerName}: ${record.message}',
      );
      if (record.error != null) raw.write(' | error: ${record.error}');
      if (record.stackTrace != null) raw.write('\n${record.stackTrace}');
      write(r.redact(raw.toString()));
    });
  }

  static void _defaultSink(String line) {
    developer.log(line, name: 'field_app');
  }
}
