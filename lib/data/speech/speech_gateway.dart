import 'package:field_app/domain/dictation.dart';

/// Something that happened during one recognition session.
sealed class SpeechEvent {
  const SpeechEvent();
}

/// Recognised text so far.
final class SpeechHeard extends SpeechEvent {
  const SpeechHeard(this.text, {required this.isFinal});
  final String text;
  final bool isFinal;
}

/// The session failed.
final class SpeechFailed extends SpeechEvent {
  const SpeechFailed(this.kind);
  final SpeechFailureKind kind;
}

/// The session is over.
final class SpeechEnded extends SpeechEvent {
  const SpeechEnded();
}

/// The platform's speech recogniser, behind an interface so dictation
/// logic is testable and no plugin type leaks into the app.
abstract interface class SpeechGateway {
  Future<bool> initialize();
  Stream<SpeechEvent> listen({required Duration maxDuration, String? localeId});
  Future<void> stop();
  Future<void> cancel();
}
