import 'dart:convert';

import 'package:field_app/domain/tile_source.dart';

const String _background = '#e8e8e8';

Map<String, Object?> _style(Map<String, Object?> source) {
  return <String, Object?>{
    'version': 8,
    'sources': <String, Object?>{'tiles': source},
    'layers': <Object?>[
      <String, Object?>{
        'id': 'background',
        'type': 'background',
        'paint': <String, Object?>{'background-color': _background},
      },
      <String, Object?>{'id': 'tiles', 'type': 'raster', 'source': 'tiles'},
    ],
  };
}

/// A MapLibre style that shows [source] live from the network.
String buildOnlineStyleJson(TileSourceConfig source) {
  return jsonEncode(
    _style(<String, Object?>{
      'type': 'raster',
      'tiles': <String>[source.urlTemplate],
      'tileSize': source.tileSize,
      'minzoom': source.minZoom,
      'maxzoom': source.maxZoom,
      'attribution': source.attribution,
    }),
  );
}

/// A MapLibre style that reads tiles from a local `.mbtiles` file.
String buildOfflineStyleJson({
  required String mbtilesPath,
  required TileSourceConfig source,
  required int minZoom,
  required int maxZoom,
}) {
  return jsonEncode(
    _style(<String, Object?>{
      'type': 'raster',
      'url': 'mbtiles://$mbtilesPath',
      'tileSize': source.tileSize,
      'minzoom': minZoom,
      'maxzoom': maxZoom,
      'attribution': source.attribution,
    }),
  );
}
