import 'dart:io';

import 'package:field_app/data/maps/mbtiles.dart';
import 'package:field_app/domain/geo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory tempDir;
  late File file;
  late MbtilesWriter writer;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('field_app_mbtiles_');
    file = File('${tempDir.path}/r.mbtiles');
    writer = MbtilesWriter.open(file);
  });
  tearDown(() {
    writer.close();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  test('a stored tile reads back with the same bytes', () {
    const TileCoord tile = TileCoord(3, 2, 1);
    writer.putTile(tile, <int>[9, 8, 7]);
    writer.close();
    final MbtilesReader reader = MbtilesReader.open(file);
    addTearDown(reader.close);
    expect(reader.tile(tile), <int>[9, 8, 7]);
    expect(reader.tile(const TileCoord(3, 2, 2)), isNull);
    expect(reader.tileCount, 1);
    writer = MbtilesWriter.open(file);
  });

  test('rows are stored in the TMS scheme', () {
    writer.putTile(const TileCoord(3, 2, 1), <int>[1]);
    writer.close();
    final Database raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
    addTearDown(raw.close);
    final ResultSet rows = raw.select(
      'SELECT zoom_level, tile_column, tile_row FROM tiles',
    );
    expect(rows.single['zoom_level'], 3);
    expect(rows.single['tile_column'], 2);
    expect(rows.single['tile_row'], 6);
    writer = MbtilesWriter.open(file);
  });

  test('metadata can be set, replaced and read', () {
    writer
      ..setMetadata('name', 'First')
      ..setMetadata('name', 'Second')
      ..setMetadata('format', 'png');
    expect(writer.metadata('name'), 'Second');
    expect(writer.metadata('format'), 'png');
    expect(writer.metadata('missing'), isNull);
  });

  test('a committed transaction keeps its tiles; rollback discards', () {
    writer
      ..begin()
      ..putTile(const TileCoord(2, 0, 0), <int>[1])
      ..commit()
      ..begin()
      ..putTile(const TileCoord(2, 1, 1), <int>[2])
      ..rollback();
    expect(writer.hasTile(const TileCoord(2, 0, 0)), isTrue);
    expect(writer.hasTile(const TileCoord(2, 1, 1)), isFalse);
  });

  test('opening a missing file for reading throws', () {
    expect(
      () => MbtilesReader.open(File('${tempDir.path}/nope.mbtiles')),
      throwsA(isA<FileSystemException>()),
    );
  });
}
