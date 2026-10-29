import 'dart:async';

import 'package:field_app/app/bootstrap.dart';
import 'package:field_app/core/logging/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';

StreamSubscription<LogRecord>? appLogSubscription;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  appLogSubscription = AppLogging.install(
    level: kReleaseMode ? Level.INFO : Level.ALL,
  );
  AppLogger('app').info('app starting');
  await bootstrapApp();
}
