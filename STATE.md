# Project State

## Environment (verified)
- Flutter 3.47.8 (stable) / Dart 3.13.7 / DevTools 2.60.0
- Host: Windows 10 Pro 22H2 (build 19045.6466)
- Shell: Git Bash (MINGW64)
- Flutter SDK: C:\Users\hp.DESKTOP-B05N7IQ\flutter
- Android toolchain: SDK 37.0.0 present; cmdline-tools MISSING; licenses unaccepted
  -> fix before first `flutter run`.

## Locked dependency versions (verified)
drift ^2.32.0 / sqlite3 ^3.8.0 / flutter_riverpod ^3.0.0 / go_router ^18.0.0
connectivity_plus ^7.0.0 / flutter_secure_storage ^11.2.0 / uuid ^4.5.1
logging ^1.3.0 / flutter_lints ^6.0.0 / build_runner ^2.4.13 / drift_dev ^2.32.0

## Architecture decisions
- Local DB = Drift + SQLite3MultipleCiphers (no sqlcipher_flutter_libs).
- State: Riverpod 3 (no riverpod_generator). DI: Riverpod.
- Routing: go_router.
- Logging: two-layer — AppLogger (call site) + AppLogging.install (root sink).
  Even a raw Logger is safe. print banned by linter.
- Time: injectable Clock. Only clock.dart may call DateTime.now(); enforced by test.
- IDs: uuid v7. Backend: custom REST; custom Drift outbox.

## Open questions
1. Key loss: (a) refuse, (b) refuse+export, (c) refuse+export+guided reset. Pending.
2. Android toolchain: cmdline-tools missing; licenses unaccepted.
3. Loop 2 bugs already identified:
   - `PRAGMA cipher;` doesn't exist; use `PRAGMA cipher_version;`.
   - createInBackground setup closure captures String across isolate — prefer
     top-level parameter passing.

## Completed loops
- Loop 0: skeleton, pubspec, analysis_options, folder structure, minimal main.dart.
- Loop 1: Clock, Redactor, AppLogger + AppLogging, tests.

## Test status
redactor_test ~13, app_logger_test 4, clock_test 7 = ~24 expected.
