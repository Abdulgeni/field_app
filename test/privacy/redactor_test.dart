import 'package:field_app/core/logging/redactor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final Redactor redactor = Redactor();
  const String opId = '0190a1b2-7c3d-7e4f-8a5b-6c7d8e9f0a1b';

  group('redact — patterns', () {
    test('strips payload values from a sync log line but keeps ids/status', () {
      const String line =
          'push failed opId=$opId entityType=field_record '
          'status=failed payload={"name":"Alice Smith",'
          '"phone":"+251911234567","notes":"Gate was locked",'
          '"age":41,"tags":["red","blue"]}';
      final String out = redactor.redact(line);
      expect(out, isNot(contains('Alice')));
      expect(out, isNot(contains('Smith')));
      expect(out, isNot(contains('251911234567')));
      expect(out, isNot(contains('Gate')));
      expect(out, isNot(contains('"age":41')));
      expect(out, isNot(contains('"red"')));
      expect(out, contains('opId=$opId'));
      expect(out, contains('entityType=field_record'));
      expect(out, contains('status=failed'));
    });

    test('masks emails and phone-like numbers in free text', () {
      final String out = redactor.redact(
        'contact alice@example.com or call +251 911 234 567 today',
      );
      expect(out, isNot(contains('alice@')));
      expect(out, isNot(contains('911')));
      expect(out, contains(Redactor.emailMask));
      expect(out, contains(Redactor.numberMask));
    });

    test('keeps UUIDs and ISO server timestamps intact', () {
      final String out = redactor.redact(
        'ack opId=$opId serverTs 2026-10-28T08:02:08Z',
      );
      expect(out, contains(opId));
      expect(out, contains('2026-10-28T08:02:08Z'));
    });

    test('masks unquoted key=value whose keys are not allow-listed', () {
      final String out = redactor.redact(
        'user=alice phone=0911234567 status=ok',
      );
      expect(out, isNot(contains('alice')));
      expect(out, isNot(contains('0911234567')));
      expect(out, contains('status=ok'));
    });
  });

  group('redact — registry', () {
    test('masks a registered literal value', () {
      final Redactor r = Redactor()..registerSensitive('John Smith');
      expect(
        r.redact('payload name=John Smith opId=x'),
        isNot(contains('John Smith')),
      );
    });

    test('longest registered value wins', () {
      final Redactor r = Redactor()
        ..registerSensitive('John')
        ..registerSensitive('John Smith');
      final String out = r.redact('name=John Smith');
      expect(out, isNot(contains('John')));
      expect(out, isNot(contains('Smith')));
    });

    test('clear() wipes the registry', () {
      final Redactor r = Redactor()..registerSensitive('secret');
      r.clear();
      expect(r.redact('secret'), 'secret');
    });

    test('blank registered values are ignored', () {
      final Redactor r = Redactor()
        ..registerSensitive('   ')
        ..registerSensitive('');
      expect(r.redact('hello'), 'hello');
    });

    test('is idempotent', () {
      final Redactor r = Redactor()..registerSensitive('John');
      final String once = r.redact('name=John');
      expect(r.redact(once), once);
    });
  });

  group('redactFields', () {
    test('keeps allow-listed ids/counters and masks everything else', () {
      final Map<String, Object?> out = redactor.redactFields(<String, Object?>{
        'opId': 'abc',
        'attemptCount': 3,
        'name': 'Alice',
        'notes': 'free text',
        'nested': <String, Object?>{'a': 1},
      });
      expect(out['opId'], 'abc');
      expect(out['attemptCount'], 3);
      expect(out['name'], Redactor.mask);
      expect(out['notes'], Redactor.mask);
      expect(out['nested'], Redactor.mask);
    });

    test('scrubs PII hidden inside an allow-listed string', () {
      final Map<String, Object?> out = redactor.redactFields(<String, Object?>{
        'status': 'failed for bob@example.com',
      });
      expect(out['status'], isNot(contains('bob@')));
    });
  });

  group('the sync-log PII contract', () {
    test('a sync log line with name + email + phone has no raw PII', () {
      final Redactor r = Redactor()..registerSensitive('Maria Garcia');
      final String line = r.redact(
        'opId=550e8400-e29b-41d4-a716-446655440000 '
        'payload.name="Maria Garcia" '
        'payload.email="maria@example.com" '
        'payload.phone="+44 20 7946 0958" '
        'status=pending',
      );
      expect(line, isNot(contains('Maria Garcia')));
      expect(line, isNot(contains('maria@example.com')));
      expect(line, isNot(contains('7946 0958')));
      expect(line, contains('opId='));
      expect(line, contains('status=pending'));
      expect(line, contains('550e8400'));
    });
  });
}
