import 'package:field_app/app/background_sync_host.dart';
import 'package:field_app/app/router.dart';
import 'package:field_app/app/sync_host.dart';
import 'package:field_app/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The largest text scale the layouts are designed and tested for.
const double maxTextScale = 2.0;

/// Root widget. Owns theming, routing and both sync hosts.
class FieldApp extends ConsumerWidget {
  /// Creates the root app widget.
  const FieldApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Field App',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      themeMode: ThemeMode.system,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      builder: (BuildContext context, Widget? child) =>
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: maxTextScale,
            child: SyncHost(
              child: BackgroundSyncHost(
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
    );
  }
}
