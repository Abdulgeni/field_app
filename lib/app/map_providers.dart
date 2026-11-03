import 'package:field_app/app/providers.dart';
import 'package:field_app/app_version.dart';
import 'package:field_app/data/location/location_service.dart';
import 'package:field_app/data/maps/offline_region_store.dart';
import 'package:field_app/data/maps/region_download_service.dart';
import 'package:field_app/data/maps/tile_downloader.dart';
import 'package:field_app/data/maps/tile_fetcher.dart';
import 'package:field_app/domain/tile_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const String _tileUrl = String.fromEnvironment('TILE_URL');
const String _tileName = String.fromEnvironment(
  'TILE_NAME',
  defaultValue: 'Map',
);
const String _tileAttribution = String.fromEnvironment('TILE_ATTRIBUTION');
const String _tileFormat = String.fromEnvironment(
  'TILE_FORMAT',
  defaultValue: 'png',
);
const int _tileMaxZoom = int.fromEnvironment('TILE_MAX_ZOOM', defaultValue: 18);
const bool _tileOfflineOk = bool.fromEnvironment('TILE_OFFLINE_OK');

final Provider<TileSourceConfig?> tileSourceProvider =
    Provider<TileSourceConfig?>((Ref ref) {
      return buildTileSource(
        url: _tileUrl,
        attribution: _tileAttribution,
        name: _tileName,
        format: _tileFormat,
        maxZoom: _tileMaxZoom,
        offlineOk: _tileOfflineOk,
      );
    });

final Provider<OfflineRegionStore> offlineRegionStoreProvider =
    Provider<OfflineRegionStore>(
      (Ref ref) => OfflineRegionStore(root: defaultMapsDirectory),
    );

final Provider<TileFetcher> tileFetcherProvider = Provider<TileFetcher>((
  Ref ref,
) {
  final HttpTileFetcher fetcher = HttpTileFetcher(
    userAgent: 'FieldApp/$kAppVersion',
  );
  ref.onDispose(fetcher.close);
  return fetcher;
});

final Provider<TileDownloader> tileDownloaderProvider =
    Provider<TileDownloader>(
      (Ref ref) => TileDownloader(fetcher: ref.watch(tileFetcherProvider)),
    );

final Provider<RegionDownloadService> regionDownloadServiceProvider =
    Provider<RegionDownloadService>((Ref ref) {
      return RegionDownloadService(
        store: ref.watch(offlineRegionStoreProvider),
        downloader: ref.watch(tileDownloaderProvider),
        clock: ref.watch(clockProvider),
        ids: ref.watch(idGeneratorProvider),
      );
    });

final offlineRegionsProvider = FutureProvider.autoDispose<List<OfflineRegion>>((
  Ref ref,
) {
  return ref.watch(offlineRegionStoreProvider).list();
});

final Provider<Future<bool> Function(String regionId)>
deleteOfflineRegionProvider = Provider<Future<bool> Function(String regionId)>((
  Ref ref,
) {
  return ref.watch(offlineRegionStoreProvider).delete;
});

/// "Ask for the user's location on demand" — replaceable in widget tests.
final Provider<Future<LocationResult> Function()>
locateProvider = Provider<Future<LocationResult> Function()>((Ref ref) {
  return () => throw UnimplementedError(
    'locateProvider must be overridden (native location requires a gateway)',
  );
});
