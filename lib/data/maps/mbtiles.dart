import 'dart:io';
import 'dart:typed_data';

import 'package:field_app/domain/geo.dart';
import 'package:sqlite3/sqlite3.dart';

/// Writes an MBTiles file (a plain SQLite database of map tiles).
///
/// NOT encrypted — the map engine must read it. Uses the default rollback
/// journal so a closed file is one self-contained file. Rows are stored
/// in the TMS scheme; this class converts from XYZ.
final class MbtilesWriter {
  MbtilesWriter._(this._db);

  static MbtilesWriter open(File file) {
    file.parent.createSync(recursive: true);
    final Database db = sqlite3.open(file.path);
    db.execute('CREATE TABLE IF NOT EXISTS metadata (name TEXT, value TEXT)');
    db.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS metadata_name ON metadata (name)',
    );
    db.execute(
      'CREATE TABLE IF NOT EXISTS tiles (zoom_level INTEGER, '
      'tile_column INTEGER, tile_row INTEGER, tile_data BLOB)',
    );
    db.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS tile_index ON tiles '
      '(zoom_level, tile_column, tile_row)',
    );
    return MbtilesWriter._(db);
  }

  final Database _db;
  bool _inTransaction = false;

  void setMetadata(String name, String value) {
    _db.execute(
      'INSERT OR REPLACE INTO metadata (name, value) VALUES (?, ?)',
      <Object?>[name, value],
    );
  }

  String? metadata(String name) {
    final ResultSet rows = _db.select(
      'SELECT value FROM metadata WHERE name = ?',
      <Object?>[name],
    );
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  bool hasTile(TileCoord tile) {
    return _db.select(
      'SELECT 1 FROM tiles WHERE zoom_level = ? AND tile_column = ? '
      'AND tile_row = ? LIMIT 1',
      <Object?>[tile.z, tile.x, tile.tmsRow],
    ).isNotEmpty;
  }

  void putTile(TileCoord tile, List<int> bytes) {
    _db.execute(
      'INSERT OR REPLACE INTO tiles (zoom_level, tile_column, tile_row, '
      'tile_data) VALUES (?, ?, ?, ?)',
      <Object?>[tile.z, tile.x, tile.tmsRow, Uint8List.fromList(bytes)],
    );
  }

  int get tileCount {
    return _db.select('SELECT count(*) AS n FROM tiles').first['n'] as int;
  }

  void begin() {
    if (_inTransaction) return;
    _db.execute('BEGIN');
    _inTransaction = true;
  }

  void commit() {
    if (!_inTransaction) return;
    _db.execute('COMMIT');
    _inTransaction = false;
  }

  void rollback() {
    if (!_inTransaction) return;
    _db.execute('ROLLBACK');
    _inTransaction = false;
  }

  void close() {
    rollback();
    _db.close();
  }
}

/// Reads an MBTiles file.
final class MbtilesReader {
  MbtilesReader._(this._db);

  static MbtilesReader open(File file) {
    if (!file.existsSync()) {
      throw const FileSystemException('mbtiles file not found');
    }
    return MbtilesReader._(sqlite3.open(file.path, mode: OpenMode.readOnly));
  }

  final Database _db;

  Map<String, String> allMetadata() {
    final Map<String, String> out = <String, String>{};
    for (final Row row in _db.select('SELECT name, value FROM metadata')) {
      final Object? name = row['name'];
      final Object? value = row['value'];
      if (name is String && value != null) out[name] = value.toString();
    }
    return out;
  }

  int get tileCount {
    return _db.select('SELECT count(*) AS n FROM tiles').first['n'] as int;
  }

  Uint8List? tile(TileCoord tile) {
    final ResultSet rows = _db.select(
      'SELECT tile_data FROM tiles WHERE zoom_level = ? AND tile_column = ? '
      'AND tile_row = ?',
      <Object?>[tile.z, tile.x, tile.tmsRow],
    );
    return rows.isEmpty ? null : rows.first['tile_data'] as Uint8List?;
  }

  void close() => _db.close();
}
