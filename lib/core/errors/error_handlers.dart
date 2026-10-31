import 'dart:ui';

import 'package:field_app/core/logging/app_logger.dart';
import 'package:flutter/foundation.dart';

/// Logs a framework error: only its TYPE, never its message, because an
/// error message can contain user data.
void handleFlutterError(FlutterErrorDetails details, AppLogger log) {
  log.severe(
    'flutter error: ${details.exception.runtimeType}',
    fields: const <String, Object?>{'status': 'framework'},
  );
}

/// Logs an uncaught asynchronous error (type only) and reports it as
/// handled so the app keeps running.
bool handlePlatformError(Object error, StackTrace stack, AppLogger log) {
  log.severe('uncaught error: ${error.runtimeType}');
  return true;
}

/// Routes framework and uncaught errors through the redacting logger.
///
/// Exists so crash information never contains user data and no
/// third-party crash SDK is needed.
void installErrorHandlers({AppLogger? logger}) {
  final AppLogger log = logger ?? AppLogger('app');
  FlutterError.onError = (FlutterErrorDetails details) {
    handleFlutterError(details, log);
    if (kDebugMode) {
      FlutterError.presentError(details);
    }
  };
  PlatformDispatcher.instance.onError =
      (Object error, StackTrace stack) => handlePlatformError(error, stack, log);
}
