import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/data/maps/mbtiles.dart';
import 'package:field_app/data/maps/offline_region_store.dart';
import 'package:field_app/data/maps/tile_downloader.dart';
import 'package:field_app/domain/geo.dart';
import 'package:field_app/domain/tile_source.dart';

/// A finished download run and the region it belongs to.
final class RegionDownloadResult {
  const RegionDownloadResult({required this.regionId, required this.result});
  final String regionId;
  final DownloadResult result;
}

/// Creates (or resumes) an offline region and downloads its tiles.
///
/// Everything that must happen before the first byte (source validation,
/// offline-policy check, size cap) happens first: a refused download
/// leaves NO file behind.
final class RegionDownloadService {
  RegionDownloadService({
    required OfflineRegionStore store,
    required TileDownloader downloader,
    required Clock clock,
    required IdGenerator ids,
  })  : _store = store,
        _downloader = downloader,
        _clock = clock,
        _ids = ids;

  final OfflineRegionStore _store;
  final TileDownloader _downloader;
  final Clock _clock;
  final IdGenerator _ids;

  Future<RegionDownloadResult> download({
    required TileSourceConfig source,
    required String name,
    required GeoBounds bounds,
    required int minZoom,
    required int maxZoom,
    String? resumeRegionId,
    CancellationToken? cancel,
    void Function(DownloadProgress progress)? onProgress,
  }) async {
    _downloader.validate(
      source: source,
      bounds: bounds,
      minZoom: minZoom,
      maxZoom: maxZoom,
    );
    final String id = resumeRegionId ?? _ids.newId();
    final MbtilesWriter writer = await _store.open(
      id: id,
      name: name,
      source: source,
      bounds: bounds,
      minZoom: minZoom,
      maxZoom: maxZoom,
      createdAt: _clock.now(),
    );
    try {
      final DownloadResult result = await _downloader.download(
        source: source,
        writer: writer,
        bounds: bounds,
        minZoom: minZoom,
        maxZoom: maxZoom,
        cancel: cancel,
        onProgress: onProgress,
      );
      return RegionDownloadResult(regionId: id, result: result);
    } finally {
      writer.close();
    }
  }
}
