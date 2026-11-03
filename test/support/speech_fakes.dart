import 'dart:async';

import 'package:field_app/data/speech/speech_gateway.dart';

final class FakeSpeechGateway implements SpeechGateway {
  bool initializeResult = true;
  Completer<void>? initializeGate;
  int initializeCalls = 0;
  int listenCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;
  SpeechEvent? onStopEmit;
  StreamController<SpeechEvent>? _events;

  bool get hasListener => _events?.hasListener ?? false;

  @override
  Future<bool> initialize() async {
    initializeCalls++;
    final Completer<void>? gate = initializeGate;
    if (gate != null) await gate.future;
    return initializeResult;
  }

  @override
  Stream<SpeechEvent> listen({
    required Duration maxDuration,
    String? localeId,
  }) {
    listenCalls++;
    final StreamController<SpeechEvent> controller =
        StreamController<SpeechEvent>();
    _events = controller;
    return controller.stream;
  }

  void emit(SpeechEvent event) => _events?.add(event);
  Future<void> end() async => _events?.close();
  void emitError() => _events?.addError(StateError('boom'));

  @override
  Future<void> stop() async {
    stopCalls++;
    final SpeechEvent? event = onStopEmit;
    if (event != null) _events?.add(event);
  }

  @override
  Future<void> cancel() async {
    cancelCalls++;
  }
}
