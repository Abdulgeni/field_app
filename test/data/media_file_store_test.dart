import 'dart:io';

import 'package:field_app/data/media/media_file_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory temp;
  late MediaFileStore store;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('field_app_files_test_');
    store = MediaFileStore(root: () async => Directory('${temp.path}/media'));
  });
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('write creates the folder and the file with the exact bytes', () async {
    final File file = await store.write(
      mediaId: 'm-1',
      bytes: <int>[1, 2, 3],
      extension: 'webp',
    );
    expect(file.path, endsWith('m-1.webp'));
    expect(file.readAsBytesSync(), <int>[1, 2, 3]);
    expect(await store.exists(file.path), isTrue);
  });

  test('unsafe ids and extensions are rejected', () async {
    for (final String id in <String>['../x', 'a/b', '', 'a b']) {
      await expectLater(
        store.write(mediaId: id, bytes: <int>[1], extension: 'webp'),
        throwsArgumentError,
        reason: id,
      );
    }
    await expectLater(
      store.write(mediaId: 'ok', bytes: <int>[1], extension: '../x'),
      throwsArgumentError,
    );
  });

  test('delete removes a managed file once', () async {
    final File file = await store.write(
      mediaId: 'm-1',
      bytes: <int>[1],
      extension: 'webp',
    );
    expect(await store.delete(file.path), isTrue);
    expect(file.existsSync(), isFalse);
    expect(await store.delete(file.path), isFalse);
  });

  test('files outside the managed folder are never read or deleted', () async {
    final File outside = File('${temp.path}/outside.txt')
      ..writeAsStringSync('keep me');
    expect(await store.exists(outside.path), isFalse);
    expect(await store.delete(outside.path), isFalse);
    expect(outside.existsSync(), isTrue);
  });

  test(
    'a path that only shares a prefix with the folder is not managed',
    () async {
      final Directory sibling = Directory('${temp.path}/media-evil')
        ..createSync();
      final File file = File('${sibling.path}/x.webp')
        ..writeAsBytesSync(<int>[1]);
      expect(await store.exists(file.path), isFalse);
      expect(await store.delete(file.path), isFalse);
    },
  );
}
