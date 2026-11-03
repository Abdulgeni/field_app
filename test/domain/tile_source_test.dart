import 'package:field_app/domain/geo.dart';
import 'package:field_app/domain/tile_source.dart';
import 'package:flutter_test/flutter_test.dart';

TileSourceConfig source({
  String url = 'https://tiles.example.org/{z}/{x}/{y}.png',
  String attribution = '© Example',
  bool offline = true,
}) {
  return TileSourceConfig(
    id: 'test',
    name: 'Test',
    urlTemplate: url,
    attribution: attribution,
    allowsOfflineDownload: offline,
  );
}

void main() {
  test('a complete source is valid', () {
    expect(source().validate(), isEmpty);
  });

  test('missing placeholders, bad scheme, empty attribution are reported', () {
    expect(
      source(url: 'https://t.example.org/{z}/{x}.png').validate(),
      contains('the URL template needs {y}'),
    );
    expect(
      source(url: 'http://t.example.org/{z}/{x}/{y}.png').validate(),
      contains('the URL must be a valid https address'),
    );
    expect(
      source(attribution: '  ').validate(),
      contains('attribution text is required'),
    );
  });

  test('tileUri substitutes zoom, column and row', () {
    expect(
      source().tileUri(const TileCoord(12, 2345, 1678)).toString(),
      'https://tiles.example.org/12/2345/1678.png',
    );
  });

  test('OSM tile hosts are blocked for offline use', () {
    expect(isBlockedForOffline('tile.openstreetmap.org'), isTrue);
    expect(isBlockedForOffline('a.tile.openstreetmap.org'), isTrue);
    expect(isBlockedForOffline('tiles.example.org'), isFalse);
    expect(isBlockedForOffline('tile.openstreetmap.org.evil.example'), isFalse);
  });

  test('offline download needs both a good host and the flag', () {
    expect(source().assertOfflineAllowed, returnsNormally);
    expect(
      source(offline: false).assertOfflineAllowed,
      throwsA(isA<OfflinePolicyViolation>()),
    );
    expect(
      source(url: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png')
          .assertOfflineAllowed,
      throwsA(isA<OfflinePolicyViolation>()),
    );
  });

  test('buildTileSource returns null for empty or invalid config', () {
    expect(buildTileSource(url: '', attribution: '© X'), isNull);
    expect(
      buildTileSource(
        url: 'https://t.example.org/{z}/{x}/{y}.png',
        attribution: '',
      ),
      isNull,
    );
  });

  test('buildTileSource maps the settings onto a source', () {
    final TileSourceConfig? built = buildTileSource(
      url: 'https://t.example.org/{z}/{x}/{y}.jpg',
      attribution: '© X',
      name: 'Terrain',
      format: 'JPEG',
      maxZoom: 16,
      offlineOk: true,
    );
    expect(built, isNotNull);
    expect(built?.format, TileFormat.jpg);
    expect(built?.maxZoom, 16);
    expect(built?.allowsOfflineDownload, isTrue);
  });

  test('tile formats parse from their usual names', () {
    expect(parseTileFormat('png'), TileFormat.png);
    expect(parseTileFormat(' JPG '), TileFormat.jpg);
    expect(parseTileFormat('webp'), TileFormat.webp);
    expect(parseTileFormat('pbf'), isNull);
  });
}
