import 'dart:io';

import 'package:field_app/data/maps/mbtiles.dart';
import 'package:field_app/domain/geo.dart';
import 'package:field_app/domain/tile_source.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<Directory> defaultMapsDirectory() async {
  final Directory base = await getApplicationSupportDirectory();
  return Directory(p.join(base.path, 'maps'));
}

/// A downloaded (or partly downloaded) map area.
final class OfflineRegion {
  const OfflineRegion({
    required this.id,
    required this.name,
    required this.bounds,
    required this.minZoom,
    required this.maxZoom,
    required this.tileCount,
    required this.complete,
    required this.bytes,
    required this.path,
    required this.format,
    required this.attribution,
    required this.createdAt,
  });

  final String id;
  final String name;
  final GeoBounds bounds;
  final int minZoom;
  final int maxZoom;
  final int tileCount;
  final bool complete;
  final int bytes;
  final String path;
  final TileFormat format;
  final String attribution;
  final DateTime? createdAt;
}

/// Manages the .mbtiles files on disk, one per region.
final class OfflineRegionStore {
  OfflineRegionStore({required Future<Directory> Function() root})
      : _root = root;

  final Future<Directory> Function() _root;

  static final RegExp _safeId = RegExp(r'^[A-Za-z0-9-]{1,64}$');

  Future<File> fileFor(String id) async {
    if (!_safeId.hasMatch(id)) {
      throw ArgumentError('unsafe region id');
    }
    final Directory root = await _root();
    return File(p.join(root.path, '$id.mbtiles'));
  }

  Future<MbtilesWriter> open({
    required String id,
    required String name,
    required TileSourceConfig source,
    required GeoBounds bounds,
    required int minZoom,
    required int maxZoom,
    required DateTime createdAt,
  }) async {
    final File file = await fileFor(id);
    final MbtilesWriter writer = MbtilesWriter.open(file);
    if (writer.metadata('x_created') == null) {
      writer
        ..setMetadata('name', name)
        ..setMetadata('type', 'baselayer')
        ..setMetadata('version', '1.0')
        ..setMetadata('format', source.format.name)
        ..setMetadata(
          'bounds',
          '${bounds.west},${bounds.south},${bounds.east},${bounds.north}',
        )
        ..setMetadata('minzoom', '$minZoom')
        ..setMetadata('maxzoom', '$maxZoom')
        ..setMetadata('attribution', source.attribution)
        ..setMetadata('x_source', source.id)
        ..setMetadata('x_complete', '0')
        ..setMetadata('x_created', createdAt.toUtc().toIso8601String());
    }
    return writer;
  }

  Future<List<OfflineRegion>> list() async {
    final Directory root = await _root();
    if (!await root.exists()) return <OfflineRegion>[];
    final List<OfflineRegion> regions = <OfflineRegion>[];
    await for (final FileSystemEntity entity in root.list()) {
      if (entity is! File || !entity.path.endsWith('.mbtiles')) continue;
      final OfflineRegion? region = _read(entity);
      if (region != null) regions.add(region);
    }
    regions.sort((OfflineRegion a, OfflineRegion b) {
      final int byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return byName != 0 ? byName : a.id.compareTo(b.id);
    });
    return regions;
  }

  Future<bool> delete(String id) async {
    final File file = await fileFor(id);
    if (!await file.exists()) return false;
    await file.delete();
    return true;
  }

  OfflineRegion? _read(File file) {
    try {
      final MbtilesReader reader = MbtilesReader.open(file);
      try {
        final Map<String, String> meta = reader.allMetadata();
        final List<double> box = (meta['bounds'] ?? '')
            .split(',')
            .map((String part) => double.parse(part.trim()))
            .toList();
        final TileFormat? format = parseTileFormat(meta['format'] ?? '');
        if (box.length != 4 || format == null) return null;
        return OfflineRegion(
          id: p.basenameWithoutExtension(file.path),
          name: meta['name'] ?? 'Map area',
          bounds: GeoBounds(
            west: box[0],
            south: box[1],
            east: box[2],
            north: box[3],
          ),
          minZoom: int.parse(meta['minzoom'] ?? '0'),
          maxZoom: int.parse(meta['maxzoom'] ?? '0'),
          tileCount: reader.tileCount,
          complete: meta['x_complete'] == '1',
          bytes: file.lengthSync(),
          path: file.path,
          format: format,
          attribution: meta['attribution'] ?? '',
          createdAt: DateTime.tryParse(meta['x_created'] ?? ''),
        );
      } finally {
        reader.close();
      }
    } on Object {
      return null;
    }
  }
}
