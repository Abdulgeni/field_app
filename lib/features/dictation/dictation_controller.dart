import 'dart:async';

import 'package:field_app/core/logging/app_logger.dart';
import 'package:field_app/data/speech/speech_gateway.dart';
import 'package:field_app/domain/dictation.dart';
import 'package:flutter/foundation.dart';

/// The state of one dictation session.
sealed class DictationState {
  const DictationState();
}

/// Nothing is happening.
final class DictationIdle extends DictationState {
  const DictationIdle();
}

/// Listening; [partial] is the text recognised so far.
final class DictationListening extends DictationState {
  const DictationListening(this.partial);
  final String partial;
}

/// A draft is ready for the user to confirm, edit or discard.
final class DictationReview extends DictationState {
  const DictationReview(this.draft);
  final String draft;
}

/// Dictation could not produce a draft.
final class DictationFailed extends DictationState {
  const DictationFailed(this.kind);
  final SpeechFailureKind kind;
}

/// Runs one dictation session and turns recognised words into a DRAFT.
///
/// The rule "speech never commits anything on its own" lives here: this
/// class only produces a [DictationReview] draft in memory. Whoever shows
/// that draft must get the user's confirmation before touching any field.
final class DictationController {
  DictationController({
    required SpeechGateway gateway,
    this.maxDuration = const Duration(seconds: 60),
    this.localeId,
  }) : _gateway = gateway;

  final Duration maxDuration;
  final String? localeId;

  final ValueNotifier<DictationState> state =
      ValueNotifier<DictationState>(const DictationIdle());

  final SpeechGateway _gateway;
  final AppLogger _log = AppLogger('speech');
  StreamSubscription<SpeechEvent>? _subscription;
  String _latest = '';
  int _session = 0;
  bool _disposed = false;

  Future<void> start() async {
    if (_disposed || state.value is DictationListening) return;
    final int session = ++_session;
    _latest = '';
    _set(const DictationListening(''));
    _log.info('dictation started');
    bool ready;
    try {
      ready = await _gateway.initialize();
    } on Object {
      ready = false;
    }
    if (_stale(session)) return;
    if (!ready) {
      _fail(SpeechFailureKind.unavailable);
      return;
    }
    _subscription = _gateway
        .listen(maxDuration: maxDuration, localeId: localeId)
        .listen(
          (SpeechEvent event) => _onEvent(session, event),
          onError: (Object _) => _onFailure(session, SpeechFailureKind.unknown),
          onDone: () => _onEnded(session),
        );
  }

  Future<void> stop() async {
    if (state.value is! DictationListening) return;
    final int session = _session;
    try {
      await _gateway.stop();
    } on Object {
      // best-effort
    }
    if (_stale(session)) return;
    _finish();
  }

  Future<void> cancel() async {
    _session++;
    _latest = '';
    await _endSubscription();
    _set(const DictationIdle());
    await _safeGatewayCancel();
  }

  void reset() {
    _session++;
    _latest = '';
    unawaited(_endSubscription());
    _set(const DictationIdle());
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _session++;
    _latest = '';
    unawaited(_endSubscription());
    unawaited(_safeGatewayCancel());
    state.dispose();
  }

  bool _stale(int session) =>
      _disposed || session != _session || state.value is! DictationListening;

  void _set(DictationState next) {
    if (!_disposed) state.value = next;
  }

  void _onEvent(int session, SpeechEvent event) {
    if (_stale(session)) return;
    switch (event) {
      case final SpeechHeard heard:
        _latest = cleanDraft(heard.text);
        if (heard.isFinal) {
          _finish();
        } else {
          _set(DictationListening(_latest));
        }
      case final SpeechFailed failed:
        _onFailure(session, failed.kind);
      case SpeechEnded():
        _onEnded(session);
    }
  }

  void _onFailure(int session, SpeechFailureKind kind) {
    if (_stale(session)) return;
    if (kind == SpeechFailureKind.noSpeech && _latest.isNotEmpty) {
      _finish();
      return;
    }
    _fail(kind);
  }

  void _onEnded(int session) {
    if (_stale(session)) return;
    _finish();
  }

  void _finish() {
    unawaited(_endSubscription());
    if (_latest.isEmpty) {
      _fail(SpeechFailureKind.noSpeech);
    } else {
      _log.info('dictation draft ready');
      _set(DictationReview(_latest));
    }
  }

  void _fail(SpeechFailureKind kind) {
    unawaited(_endSubscription());
    _log.info('dictation failed',
        fields: <String, Object?>{'status': kind.name});
    _set(DictationFailed(kind));
  }

  Future<void> _endSubscription() async {
    final StreamSubscription<SpeechEvent>? subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
  }

  Future<void> _safeGatewayCancel() async {
    try {
      await _gateway.cancel();
    } on Object {
      // nothing to recover
    }
  }
}
