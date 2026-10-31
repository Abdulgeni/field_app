import 'package:field_app/data/db/enums.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/features/review/review_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('displayValue unquotes, names null, tolerates bad JSON', () {
    expect(displayValue('"hello"'), 'hello');
    expect(displayValue('42'), '42');
    expect(displayValue('null'), '(empty)');
    expect(displayValue('not json'), 'not json');
  });

  test('shortId caps at 8 characters', () {
    expect(shortId('abc'), 'abc');
    expect(shortId('dev-remote-123'), 'dev-remo');
  });

  test('labelForKey finds a label or falls back to the key', () {
    const specs = <FormFieldSpec>[
      FormFieldSpec(key: 'field_1', label: 'Name'),
    ];
    expect(labelForKey(specs, 'field_1'), 'Name');
    expect(labelForKey(specs, 'field_9'), 'field_9');
  });

  test('describeParty says "This device" only for this device', () {
    expect(
      describeParty(deviceId: 'd1', userId: 'u1', thisDeviceId: 'd1'),
      'This device',
    );
    expect(
      describeParty(
        deviceId: 'dev-remote-123',
        userId: 'user-remote-123',
        thisDeviceId: 'd1',
      ),
      'Device dev-remo, user user-rem',
    );
  });

  test('every conflict outcome has its own text', () {
    final texts = <String>{
      for (final o in ConflictOutcome.values) outcomeText(o),
    };
    expect(texts, hasLength(ConflictOutcome.values.length));
  });
}
