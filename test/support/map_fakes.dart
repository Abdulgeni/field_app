import 'dart:io';
import 'dart:typed_data';

import 'package:field_app/data/maps/tile_fetcher.dart';
import 'package:field_app/domain/geo.dart';
import 'package:field_app/domain/tile_source.dart';
import 'package:flutter_test/flutter_test.dart';

const TileSourceConfig testSource = TileSourceConfig(
  id: 'test',
  name: 'Test',
  urlTemplate: 'https://tiles.example.org/{z}/{x}/{y}.png',
  attribution: '© Example',
  allowsOfflineDownload: true,
);

GeoBounds tinyBounds() => GeoBounds.around(GeoPoint(9.0, 38.75), 1);

TileFetchResult okTile() => TileBytes(Uint8List.fromList(<int>[1, 2, 3]));

final class FakeTileFetcher implements TileFetcher {
  FakeTileFetcher([TileFetchResult Function(Uri uri, int attempt)? respond])
      : respond = respond ?? ((Uri uri, int attempt) => okTile());

  final TileFetchResult Function(Uri uri, int attempt) respond;
  final List<Uri> calls = <Uri>[];
  int maxConcurrent = 0;
  int _concurrent = 0;
  final Map<String, int> _perUri = <String, int>{};

  @override
  Future<TileFetchResult> fetch(Uri uri) async {
    calls.add(uri);
    _concurrent++;
    if (_concurrent > maxConcurrent) maxConcurrent = _concurrent;
    try {
      await Future<void>.delayed(Duration.zero);
      final int attempt = (_perUri[uri.toString()] ?? 0) + 1;
      _perUri[uri.toString()] = attempt;
      return respond(uri, attempt);
    } finally {
      _concurrent--;
    }
  }
}

/// Creates a temp folder for a test. Cleanup is best-effort: on Windows,
/// a still-open SQLite handle makes `deleteSync` fail, and a leftover
/// directory is harmless.
Directory makeTempDir() {
  final Directory dir = Directory.systemTemp.createTempSync('field_app_maps_');
  addTearDown(() {
    try {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows lock held by a still-open sqlite3 handle; ignore.
    }
  });
  return dir;
}
