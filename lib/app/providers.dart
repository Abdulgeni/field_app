import 'package:field_app/app/router.dart';
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/logging/redactor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// App-wide time source. Override with a `ManualClock` in tests.
final Provider<Clock> clockProvider = Provider<Clock>(
  (Ref ref) => const SystemClock(),
);

/// App-wide redactor.
final Provider<Redactor> redactorProvider = Provider<Redactor>(
  (Ref ref) => Redactor(),
);

/// The app router, disposed with the container.
final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  final GoRouter router = buildRouter();
  ref.onDispose(router.dispose);
  return router;
});
