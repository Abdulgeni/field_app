import 'package:field_app/data/speech/speech_gateway.dart';
import 'package:field_app/domain/dictation.dart';
import 'package:field_app/features/dictation/dictation_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/speech_fakes.dart';

void main() {
  late FakeSpeechGateway gateway;
  late DictationController controller;

  setUp(() {
    gateway = FakeSpeechGateway();
    controller = DictationController(gateway: gateway);
  });
  tearDown(() => controller.dispose());

  DictationState state() => controller.state.value;

  Future<void> started() async {
    await controller.start();
    await pumpEventQueue();
  }

  Future<void> heard(String text, {bool isFinal = false}) async {
    gateway.emit(SpeechHeard(text, isFinal: isFinal));
    await pumpEventQueue();
  }

  test('start moves to listening and begins one session', () async {
    await started();
    expect(state(), isA<DictationListening>());
    expect(gateway.listenCalls, 1);
  });

  test('partial results update the live text', () async {
    await started();
    await heard('hello');
    await heard('hello  wor');
    expect((state() as DictationListening).partial, 'hello wor');
  });

  test('a final result ends in review with the cleaned draft', () async {
    await started();
    await heard('  gate was\nlocked ', isFinal: true);
    expect(state(), isA<DictationReview>());
    expect((state() as DictationReview).draft, 'gate was locked');
  });

  test('stop moves to review with what was heard so far', () async {
    await started();
    await heard('half a sentence');
    await controller.stop();
    expect(gateway.stopCalls, 1);
    expect((state() as DictationReview).draft, 'half a sentence');
  });

  test(
    'stopping before anything was heard is a "nothing heard" failure',
    () async {
      await started();
      await controller.stop();
      expect(state(), isA<DictationFailed>());
      expect((state() as DictationFailed).kind, SpeechFailureKind.noSpeech);
    },
  );

  test('cancel discards everything and ignores late events', () async {
    await started();
    await heard('secret words');
    await controller.cancel();
    gateway.emit(const SpeechHeard('late words', isFinal: true));
    await pumpEventQueue();
    expect(state(), isA<DictationIdle>());
    expect(gateway.cancelCalls, 1);
  });

  test('unavailable recogniser fails without listening', () async {
    gateway.initializeResult = false;
    await started();
    expect(state(), isA<DictationFailed>());
    expect((state() as DictationFailed).kind, SpeechFailureKind.unavailable);
    expect(gateway.listenCalls, 0);
  });

  test('every failure kind becomes a failed state', () async {
    for (final SpeechFailureKind kind in <SpeechFailureKind>[
      SpeechFailureKind.permissionDenied,
      SpeechFailureKind.onDeviceUnavailable,
      SpeechFailureKind.busy,
      SpeechFailureKind.unknown,
    ]) {
      controller.reset();
      await started();
      gateway.emit(SpeechFailed(kind));
      await pumpEventQueue();
      expect(state(), isA<DictationFailed>(), reason: kind.name);
      expect((state() as DictationFailed).kind, kind);
    }
  });

  test('"no speech" after words were heard still offers the draft', () async {
    await started();
    await heard('I said something');
    gateway.emit(const SpeechFailed(SpeechFailureKind.noSpeech));
    await pumpEventQueue();
    expect((state() as DictationReview).draft, 'I said something');
  });

  test('recogniser ending with text offers the draft', () async {
    await started();
    await heard('some words');
    gateway.emit(const SpeechEnded());
    await pumpEventQueue();
    expect(state(), isA<DictationReview>());
  });

  test('events after review are ignored', () async {
    await started();
    await heard('first', isFinal: true);
    gateway.emit(const SpeechHeard('second', isFinal: true));
    await pumpEventQueue();
    expect((state() as DictationReview).draft, 'first');
  });

  test('starting while listening does nothing', () async {
    await started();
    await started();
    expect(gateway.listenCalls, 1);
  });

  test('reset forgets the text and a new session can start', () async {
    await started();
    await heard('old', isFinal: true);
    controller.reset();
    expect(state(), isA<DictationIdle>());
    await started();
    await heard('new', isFinal: true);
    expect((state() as DictationReview).draft, 'new');
  });

  test('states never reveal the words in their string form', () {
    expect(
      const DictationReview('top secret').toString(),
      isNot(contains('secret')),
    );
    expect(
      const DictationListening('top secret').toString(),
      isNot(contains('secret')),
    );
  });
}
