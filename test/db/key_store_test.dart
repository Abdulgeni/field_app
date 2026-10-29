import 'dart:math';

import 'package:field_app/data/db/key_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('generateDatabaseKey', () {
    test('produces 64 lowercase hex characters', () {
      final String key = generateDatabaseKey();
      expect(key, hasLength(64));
      expect(isValidDatabaseKey(key), isTrue);
    });

    test('is deterministic for a seeded random', () {
      expect(
        generateDatabaseKey(random: Random(1)),
        generateDatabaseKey(random: Random(1)),
      );
    });

    test('differs for different seeds', () {
      expect(
        generateDatabaseKey(random: Random(1)),
        isNot(generateDatabaseKey(random: Random(2))),
      );
    });
  });

  test('isValidDatabaseKey rejects short, uppercase, non-hex and quoted', () {
    expect(isValidDatabaseKey('abc'), isFalse);
    expect(isValidDatabaseKey('A' * 64), isFalse);
    expect(isValidDatabaseKey('g' * 64), isFalse);
    expect(isValidDatabaseKey("${'a' * 63}'"), isFalse);
  });

  group('InMemoryKeyStore', () {
    test('starts empty, then returns what was written', () async {
      final InMemoryKeyStore store = InMemoryKeyStore();
      final String key = generateDatabaseKey();
      expect(await store.read(), isNull);
      await store.write(key);
      expect(await store.read(), key);
    });

    test('delete removes the key and write rejects malformed keys', () async {
      final InMemoryKeyStore store = InMemoryKeyStore(
        initialKey: generateDatabaseKey(),
      );
      await store.delete();
      expect(await store.read(), isNull);
      expect(() => store.write('nope'), throwsArgumentError);
    });
  });
}
