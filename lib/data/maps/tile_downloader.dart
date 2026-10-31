import 'package:field_app/data/maps/mbtiles.dart';
import 'package:field_app/data/maps/tile_fetcher.dart';
import 'package:field_app/domain/geo.dart';
import 'package:field_app/domain/tile_source.dart';

/// Lets the caller stop a download; tiles in flight finish.
final class CancellationToken {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() => _cancelled = true;
}

/// Running totals of a download.
final class DownloadProgress {
  const DownloadProgress({
    required this.total,
    required this.stored,
    required this.skipped,
    required this.missing,
    required this.failed,
  });
  final int total;
  final int stored;
  final int skipped;
  final int missing;
  final int failed;

  int get processed => stored + skipped + missing + failed;
  double get fraction => total == 0 ? 1 : processed / total;
}

enum DownloadOutcome { complete, incomplete, cancelled }

/// The result of one download run.
final class DownloadResult {
  const DownloadResult({required this.outcome, required this.progress});
  final DownloadOutcome outcome;
  final DownloadProgress progress;
}

class _Counters {
  _Counters(this.total);
  final int total;
  int stored = 0;
  int skipped = 0;
  int missing = 0;
  int failed = 0;

  DownloadProgress snapshot() => DownloadProgress(
        total: total,
        stored: stored,
        skipped: skipped,
        missing: missing,
        failed: failed,
      );
}

/// Pre-caches a region's tiles into an MBTiles file.
///
/// Refuses sources that do not allow offline use BEFORE any network
/// traffic, caps the region size, limits parallelism, retries transient
/// failures with backoff, skips tiles already stored (so a run resumes),
/// and records in the file whether it is complete.
final class TileDownloader {
  TileDownloader({
    required TileFetcher fetcher,
    this.concurrency = 2,
    this.maxAttempts = 3,
    this.maxTilesPerRegion = defaultMaxTilesPerRegion,
    Future<void> Function(Duration)? wait,
  })  : _fetcher = fetcher,
        _wait = wait ?? Future<void>.delayed;

  final int concurrency;
  final int maxAttempts;
  final int maxTilesPerRegion;
  final TileFetcher _fetcher;
  final Future<void> Function(Duration) _wait;

  RegionPlan validate({
    required TileSourceConfig source,
    required GeoBounds bounds,
    required int minZoom,
    required int maxZoom,
  }) {
    source.requireValid();
    source.assertOfflineAllowed();
    if (minZoom < source.minZoom || maxZoom > source.maxZoom) {
      throw ArgumentError('zoom range outside the tile source range');
    }
    return RegionPlan(
      bounds: bounds,
      minZoom: minZoom,
      maxZoom: maxZoom,
      maxTiles: maxTilesPerRegion,
    );
  }

  Future<DownloadResult> download({
    required TileSourceConfig source,
    required MbtilesWriter writer,
    required GeoBounds bounds,
    required int minZoom,
    required int maxZoom,
    CancellationToken? cancel,
    void Function(DownloadProgress progress)? onProgress,
  }) async {
    final RegionPlan plan = validate(
      source: source,
      bounds: bounds,
      minZoom: minZoom,
      maxZoom: maxZoom,
    );
    final _Counters counters = _Counters(plan.tileCount);
    final Iterator<TileCoord> tiles = plan.tiles.iterator;
    int inTransaction = 0;
    writer.setMetadata('x_complete', '0');
    writer.begin();

    Future<void> worker() async {
      while (true) {
        if (cancel?.isCancelled ?? false) return;
        if (!tiles.moveNext()) return;
        await _fetchOne(source, writer, tiles.current, counters);
        inTransaction++;
        if (inTransaction >= 50) {
          writer.commit();
          writer.begin();
          inTransaction = 0;
        }
        onProgress?.call(counters.snapshot());
      }
    }

    try {
      await Future.wait(<Future<void>>[
        for (int i = 0; i < concurrency; i++) worker(),
      ]);
    } finally {
      writer.commit();
    }
    final bool cancelled = cancel?.isCancelled ?? false;
    final bool complete = !cancelled && counters.failed == 0;
    writer.setMetadata('x_complete', complete ? '1' : '0');
    return DownloadResult(
      outcome: complete
          ? DownloadOutcome.complete
          : (cancelled ? DownloadOutcome.cancelled : DownloadOutcome.incomplete),
      progress: counters.snapshot(),
    );
  }

  Future<void> _fetchOne(
    TileSourceConfig source,
    MbtilesWriter writer,
    TileCoord tile,
    _Counters counters,
  ) async {
    if (writer.hasTile(tile)) {
      counters.skipped++;
      return;
    }
    final Uri uri = source.tileUri(tile);
    for (int attempt = 1;; attempt++) {
      final TileFetchResult result = await _fetcher.fetch(uri);
      switch (result) {
        case final TileBytes found:
          writer.putTile(tile, found.bytes);
          counters.stored++;
          return;
        case TileMissing():
          counters.missing++;
          return;
        case final TileFailure failure:
          if (failure.retryable && attempt < maxAttempts) {
            await _wait(Duration(milliseconds: 500 * (1 << (attempt - 1))));
            continue;
          }
          counters.failed++;
          return;
      }
    }
  }
}
