import 'dart:io';

import 'package:field_app/app/device_identity.dart';
import 'package:field_app/app_version.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  test('device id is created once and then stays the same', () async {
    final String first = await loadOrCreateDeviceId(
      db,
      SequentialIdGenerator(prefix: 'dev'),
    );
    final String second = await loadOrCreateDeviceId(
      db,
      SequentialIdGenerator(prefix: 'other'),
    );
    expect(first, 'dev-1');
    expect(second, first);
  });

  test('empty stored value replaced by fresh id', () async {
    await db
        .into(db.appMeta)
        .insert(AppMetaCompanion.insert(entryKey: 'device_id', entryValue: ''));
    final String id = await loadOrCreateDeviceId(
      db,
      SequentialIdGenerator(prefix: 'dev'),
    );
    expect(id, 'dev-1');
  });

  test('different databases get different ids', () async {
    final AppDatabase other = AppDatabase.inMemory();
    addTearDown(other.close);
    final String a = await loadOrCreateDeviceId(
      db,
      SequentialIdGenerator(prefix: 'a'),
    );
    final String b = await loadOrCreateDeviceId(
      other,
      SequentialIdGenerator(prefix: 'b'),
    );
    expect(a, isNot(b));
  });

  test('kAppVersion matches pubspec.yaml version', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    final RegExpMatch? match = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match?.group(1), kAppVersion);
  });
}
