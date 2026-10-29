import 'package:field_app/app/router.dart';
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/logging/redactor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final Provider<Clock> clockProvider =
    Provider<Clock>((Ref ref) => const SystemClock());

final Provider<Redactor> redactorProvider =
    Provider<Redactor>((Ref ref) => Redactor());

final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  final GoRouter router = buildRouter();
  ref.onDispose(router.dispose);
  return router;
});
