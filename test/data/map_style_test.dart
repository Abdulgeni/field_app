import 'dart:convert';

import 'package:field_app/data/maps/map_style.dart';
import 'package:field_app/domain/tile_source.dart';
import 'package:flutter_test/flutter_test.dart';

const TileSourceConfig _testSource = TileSourceConfig(
  id: 'test',
  name: 'Test',
  urlTemplate: 'https://tiles.example.org/{z}/{x}/{y}.png',
  attribution: '© Example',
  allowsOfflineDownload: true,
);

Map<String, dynamic> decode(String json) =>
    jsonDecode(json) as Map<String, dynamic>;

Map<String, dynamic> tilesSource(Map<String, dynamic> style) =>
    (style['sources'] as Map<String, dynamic>)['tiles'] as Map<String, dynamic>;

void main() {
  test('online style points a raster source at the URL template', () {
    final Map<String, dynamic> style = decode(
      buildOnlineStyleJson(_testSource),
    );
    final Map<String, dynamic> tiles = tilesSource(style);
    expect(style['version'], 8);
    expect(tiles['type'], 'raster');
    expect(tiles['tiles'], <String>[_testSource.urlTemplate]);
    expect(tiles['tileSize'], 256);
    expect(tiles['attribution'], '© Example');
  });

  test('offline style reads the mbtiles file', () {
    final Map<String, dynamic> style = decode(
      buildOfflineStyleJson(
        mbtilesPath: '/data/maps/abc.mbtiles',
        source: _testSource,
        minZoom: 10,
        maxZoom: 15,
      ),
    );
    final Map<String, dynamic> tiles = tilesSource(style);
    expect(tiles['url'], 'mbtiles:///data/maps/abc.mbtiles');
    expect(tiles.containsKey('tiles'), isFalse);
    expect(tiles['minzoom'], 10);
    expect(tiles['maxzoom'], 15);
  });

  test('both styles draw a background then the raster layer', () {
    for (final String json in <String>[
      buildOnlineStyleJson(_testSource),
      buildOfflineStyleJson(
        mbtilesPath: '/x.mbtiles',
        source: _testSource,
        minZoom: 0,
        maxZoom: 5,
      ),
    ]) {
      final List<dynamic> layers = decode(json)['layers'] as List<dynamic>;
      expect(
        layers.map((dynamic l) => (l as Map<String, dynamic>)['type']).toList(),
        <String>['background', 'raster'],
      );
    }
  });
}
