import 'dart:convert';

import 'package:field_app/domain/form_definition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const List<FormFieldSpec> specs = <FormFieldSpec>[
    FormFieldSpec(key: 'a', label: 'A'),
    FormFieldSpec(key: 'b', label: 'B'),
  ];

  test('parseFormFields reads keys and labels', () {
    final parsed = parseFormFields(
      '{"fields":[{"key":"name","label":"Name"},{"key":"age","label":" Age "}]}',
    );
    expect(parsed.map((s) => s.key), ['name', 'age']);
    expect(parsed.map((s) => s.label), ['Name', 'Age']);
  });

  test('parseFormFields skips malformed and duplicate', () {
    final parsed = parseFormFields(
      '{"fields":[1,"x",{"label":"no key"},{"key":""},'
      '{"key":"k","label":"First"},{"key":"k","label":"Dup"},{"key":"nolabel"}]}',
    );
    expect(parsed.map((s) => s.key), ['k', 'nolabel']);
    expect(parsed.first.label, 'First');
    expect(parsed.last.label, 'nolabel');
  });

  test('parseFormFields returns empty for invalid JSON', () {
    expect(parseFormFields('not json'), isEmpty);
    expect(parseFormFields('[1,2]'), isEmpty);
  });

  test('parseFormFields returns empty when fields is missing', () {
    expect(parseFormFields('{}'), isEmpty);
    expect(parseFormFields('{"fields":"x"}'), isEmpty);
  });

  test('buildFormDefinition round-trips', () {
    final json = buildFormDefinition(['Name', 'Phone']);
    final parsed = parseFormFields(json);
    expect(parsed.map((s) => s.key), ['field_1', 'field_2']);
    expect(parsed.map((s) => s.label), ['Name', 'Phone']);
    expect(jsonDecode(json), isA<Map<String, dynamic>>());
  });

  test('splitLabels trims and drops empties', () {
    expect(splitLabels(' Name, ,Phone\n\nNotes ,'), ['Name', 'Phone', 'Notes']);
  });

  test('splitLabels caps at maxFormFields', () {
    final many = List.generate(80, (i) => 'f$i').join(',');
    expect(splitLabels(many), hasLength(maxFormFields));
  });

  test('fieldsForCreate keeps trimmed non-empty', () {
    expect(fieldsForCreate(specs, {'a': '  hi ', 'b': '   '}), {'a': 'hi'});
  });

  test('fieldsForUpdate changes/clears/skips', () {
    final changes = fieldsForUpdate(
      specs,
      {'a': 'new', 'b': ''},
      {'a': 'old', 'b': 'was set'},
    );
    expect(changes, {'a': 'new', 'b': null});
    expect(
      fieldsForUpdate(specs, {'a': 'same', 'b': ''}, {'a': 'same'}),
      isEmpty,
    );
  });

  test('fieldsForUpdate detects type change from non-string before to text', () {
    // Loop 23: fields now have types. A field with type text that was
    // previously 42 (int) is now '42' (string) ? a real type change.
    expect(fieldsForUpdate(specs, {'a': '42', 'b': ''}, {'a': 42}), {'a': '42'});
  });

  test('textsFromData shows empty for missing', () {
    expect(textsFromData(specs, {'a': 7}), {'a': '7', 'b': ''});
  });

  test('recordTitle uses first non-empty', () {
    expect(recordTitle(specs, {'a': '  ', 'b': 'Beta'}), 'Beta');
  });

  test('recordTitle falls back', () {
    expect(recordTitle(specs, {}), untitledRecord);
    expect(recordTitle(const [], {'a': 1}), untitledRecord);
  });

  test('decodeRecordData handles unreadable input', () {
    expect(decodeRecordData('garbage'), isEmpty);
    expect(decodeRecordData('{"a":1}'), {'a': 1});
  });
}
