import 'dart:async';

import 'package:field_app/data/speech/speech_gateway.dart';
import 'package:field_app/domain/dictation.dart';
import 'package:speech_to_text/speech_recognition_error.dart' as stt;
import 'package:speech_to_text/speech_recognition_result.dart' as stt;
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Production [SpeechGateway] backed by the `speech_to_text` plugin.
///
/// Requests on-device recognition, partial results and dictation mode.
/// Needs RECORD_AUDIO + INTERNET + RecognitionService `<queries>` on Android,
/// NSSpeechRecognitionUsageDescription + NSMicrophoneUsageDescription on
/// iOS. Never logs words or error text.
final class SpeechToTextGateway implements SpeechGateway {
  SpeechToTextGateway({stt.SpeechToText? speech})
      : _speech = speech ?? stt.SpeechToText();

  final stt.SpeechToText _speech;
  StreamController<SpeechEvent>? _events;
  bool _ready = false;

  @override
  Future<bool> initialize() async {
    if (_ready) return true;
    _ready = await _speech.initialize(
      onStatus: _onStatus,
      onError: _onError,
    );
    return _ready;
  }

  @override
  Stream<SpeechEvent> listen({
    required Duration maxDuration,
    String? localeId,
  }) {
    final StreamController<SpeechEvent> controller =
        StreamController<SpeechEvent>();
    _events = controller;
    unawaited(_begin(controller, maxDuration, localeId));
    return controller.stream;
  }

  Future<void> _begin(
    StreamController<SpeechEvent> controller,
    Duration maxDuration,
    String? localeId,
  ) async {
    try {
      await _speech.listen(
        onResult: (stt.SpeechRecognitionResult result) {
          if (!controller.isClosed) {
            controller.add(
              SpeechHeard(result.recognizedWords, isFinal: result.finalResult),
            );
          }
        },
        listenOptions: stt.SpeechListenOptions(
          onDevice: true,
          partialResults: true,
          cancelOnError: true,
          listenMode: stt.ListenMode.dictation,
          listenFor: maxDuration,
          pauseFor: const Duration(seconds: 4),
          localeId: localeId,
        ),
      );
    } on Object {
      if (!controller.isClosed) {
        controller.add(const SpeechFailed(SpeechFailureKind.unknown));
      }
    }
  }

  void _onStatus(String status) {
    if (status != 'done') return;
    final StreamController<SpeechEvent>? controller = _events;
    if (controller != null && !controller.isClosed) {
      controller.add(const SpeechEnded());
      unawaited(controller.close());
    }
    _events = null;
  }

  void _onError(stt.SpeechRecognitionError error) {
    final StreamController<SpeechEvent>? controller = _events;
    if (controller != null && !controller.isClosed) {
      controller.add(SpeechFailed(speechFailureFromError(error.errorMsg)));
    }
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() async {
    final StreamController<SpeechEvent>? controller = _events;
    _events = null;
    await _speech.cancel();
    if (controller != null && !controller.isClosed) {
      await controller.close();
    }
  }
}
