import 'package:field_app/domain/dictation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('cleanDraft', () {
    test('collapses whitespace and new lines and trims', () {
      expect(cleanDraft('  hello \n\n  world\t again  '), 'hello world again');
    });

    test('an empty or blank input stays empty', () {
      expect(cleanDraft(''), '');
      expect(cleanDraft('  \n '), '');
    });

    test(
      'keeps at most maxDraftChars characters without splitting symbols',
      () {
        final String long = '😀' * (maxDraftChars + 50);
        final String cleaned = cleanDraft(long);
        expect(cleaned.runes.length, maxDraftChars);
        expect(cleaned.runes.every((int r) => r == 0x1F600), isTrue);
      },
    );
  });

  group('mergeDraft', () {
    test('append adds a single space after existing text', () {
      expect(
        mergeDraft(
          existing: 'Gate was locked.  ',
          draft: ' we came back later ',
          mode: DraftInsertMode.append,
        ),
        'Gate was locked. we came back later',
      );
    });

    test('append to an empty field is just the draft', () {
      expect(
        mergeDraft(existing: '', draft: 'hello', mode: DraftInsertMode.append),
        'hello',
      );
    });

    test('replace discards the existing text', () {
      expect(
        mergeDraft(
          existing: 'old text',
          draft: 'new text',
          mode: DraftInsertMode.replace,
        ),
        'new text',
      );
    });

    test('an empty draft never changes the field, in either mode', () {
      for (final DraftInsertMode mode in DraftInsertMode.values) {
        expect(
          mergeDraft(existing: 'keep me', draft: '  \n ', mode: mode),
          'keep me',
        );
      }
    });
  });

  group('speechFailureFromError', () {
    test('maps the known message families', () {
      expect(
        speechFailureFromError('error_permission'),
        SpeechFailureKind.permissionDenied,
      );
      expect(
        speechFailureFromError('error_language_unavailable'),
        SpeechFailureKind.onDeviceUnavailable,
      );
      expect(
        speechFailureFromError('error_network'),
        SpeechFailureKind.onDeviceUnavailable,
      );
      expect(speechFailureFromError('error_busy'), SpeechFailureKind.busy);
      expect(
        speechFailureFromError('error_no_match'),
        SpeechFailureKind.noSpeech,
      );
    });

    test('matching is case-insensitive and unknown messages are unknown', () {
      expect(
        speechFailureFromError('ERROR_PERMISSION'),
        SpeechFailureKind.permissionDenied,
      );
      expect(
        speechFailureFromError('something odd'),
        SpeechFailureKind.unknown,
      );
    });
  });

  test('every failure kind has its own readable message', () {
    final Set<String> messages = <String>{
      for (final SpeechFailureKind kind in SpeechFailureKind.values)
        dictationFailureMessage(kind),
    };
    expect(messages, hasLength(SpeechFailureKind.values.length));
  });
}
