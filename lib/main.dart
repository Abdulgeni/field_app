import 'dart:async';

import 'package:field_app/app/app.dart';
import 'package:field_app/core/logging/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

StreamSubscription<LogRecord>? appLogSubscription;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  appLogSubscription = AppLogging.install(
    level: kReleaseMode ? Level.INFO : Level.ALL,
  );
  AppLogger('app').info('app starting');
  runApp(const ProviderScope(child: FieldApp()));
}
