import 'package:field_app/app/background_sync_host.dart';
import 'package:field_app/app/router.dart';
import 'package:field_app/app/sync_host.dart';
import 'package:field_app/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Root widget. Owns theming, routing and both sync hosts so
/// feature code only adds routes and never touches app-level config.
class FieldApp extends ConsumerWidget {
  const FieldApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Field App',
      routerConfig: ref.watch(routerProvider),
      themeMode: ThemeMode.system,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      builder: (BuildContext context, Widget? child) => SyncHost(
        child: BackgroundSyncHost(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
