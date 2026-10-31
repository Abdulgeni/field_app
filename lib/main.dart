import 'dart:async';

import 'package:field_app/app/bootstrap.dart';
import 'package:field_app/core/errors/error_handlers.dart';
import 'package:field_app/core/logging/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';

/// Keeps the root log listener alive for the life of the process.
StreamSubscription<LogRecord>? appLogSubscription;

/// Entry point. Installs redacted logging and error handlers first so even
/// startup problems are logged safely (type only, never user data), then
/// hands over to [bootstrapApp].
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  appLogSubscription = AppLogging.install(
    level: kReleaseMode ? Level.INFO : Level.ALL,
  );
  installErrorHandlers();
  AppLogger('app').info('app starting');
  await bootstrapApp();
}
