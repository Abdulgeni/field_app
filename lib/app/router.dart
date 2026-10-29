import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Route path constants.
abstract final class AppRoutes {
  static const String home = '/';
}

/// Builds the app router. Fresh per call so tests and DI can dispose it.
GoRouter buildRouter() {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        builder: (BuildContext context, GoRouterState state) =>
            const HomePlaceholderPage(),
      ),
    ],
  );
}

/// Temporary home screen. Replaced by the real record list later.
class HomePlaceholderPage extends StatelessWidget {
  const HomePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Loop 1 scaffold OK')));
  }
}
