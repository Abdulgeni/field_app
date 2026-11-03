import 'dart:io';

import 'package:field_app/data/maps/mbtiles.dart';
import 'package:field_app/data/maps/tile_downloader.dart';
import 'package:field_app/data/maps/tile_fetcher.dart';
import 'package:field_app/domain/geo.dart';
import 'package:field_app/domain/tile_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_fakes.dart';

void main() {
  late MbtilesWriter writer;
  late GeoBounds bounds;
  late int total;

  setUp(() {
    writer = MbtilesWriter.open(File('${makeTempDir().path}/r.mbtiles'));
    bounds = tinyBounds();
    total = countTiles(bounds, 14, 15);
  });
  tearDown(() {
    // Close before the temp dir cleanup runs.
    try {
      writer.close();
    } on Object {
      // already closed
    }
  });

  TileDownloader downloader(
    FakeTileFetcher fetcher, {
    int concurrency = 2,
    int maxAttempts = 3,
    int maxTiles = defaultMaxTilesPerRegion,
  }) {
    return TileDownloader(
      fetcher: fetcher,
      concurrency: concurrency,
      maxAttempts: maxAttempts,
      maxTilesPerRegion: maxTiles,
      wait: (Duration d) async {},
    );
  }

  Future<DownloadResult> run(
    TileDownloader d, {
    TileSourceConfig source = testSource,
    CancellationToken? cancel,
    void Function(DownloadProgress)? onProgress,
  }) {
    return d.download(
      source: source,
      writer: writer,
      bounds: bounds,
      minZoom: 14,
      maxZoom: 15,
      cancel: cancel,
      onProgress: onProgress,
    );
  }

  test('downloads and stores every tile, marks complete', () async {
    final FakeTileFetcher fetcher = FakeTileFetcher();
    final DownloadResult result = await run(downloader(fetcher));
    expect(total, greaterThan(2));
    expect(result.outcome, DownloadOutcome.complete);
    expect(result.progress.stored, total);
    expect(writer.tileCount, total);
    expect(writer.metadata('x_complete'), '1');
  });

  test('a second run skips everything already stored', () async {
    final FakeTileFetcher fetcher = FakeTileFetcher();
    final TileDownloader d = downloader(fetcher);
    await run(d);
    final int calls = fetcher.calls.length;
    final DownloadResult again = await run(d);
    expect(again.progress.skipped, total);
    expect(fetcher.calls.length, calls);
  });

  test('missing tiles are counted as missing, not failed', () async {
    final FakeTileFetcher fetcher = FakeTileFetcher(
      (Uri uri, int attempt) =>
          uri.path.startsWith('/15/') ? const TileMissing() : okTile(),
    );
    final DownloadResult result = await run(downloader(fetcher));
    expect(result.outcome, DownloadOutcome.complete);
    expect(result.progress.missing, greaterThan(0));
    expect(result.progress.failed, 0);
  });

  test('a retryable failure retries then succeeds', () async {
    final FakeTileFetcher fetcher = FakeTileFetcher(
      (Uri uri, int attempt) => attempt < 3
          ? const TileFailure(retryable: true, reason: 'HTTP 503')
          : okTile(),
    );
    final DownloadResult result = await run(downloader(fetcher));
    expect(result.outcome, DownloadOutcome.complete);
    expect(result.progress.failed, 0);
  });

  test(
    'exhausted retries fail only that tile; the rest still download',
    () async {
      String? doomed;
      final FakeTileFetcher fetcher = FakeTileFetcher((Uri uri, int attempt) {
        doomed ??= uri.toString();
        return uri.toString() == doomed
            ? const TileFailure(retryable: true, reason: 'HTTP 503')
            : okTile();
      });
      final DownloadResult result = await run(
        downloader(fetcher, concurrency: 1, maxAttempts: 2),
      );
      expect(result.outcome, DownloadOutcome.incomplete);
      expect(result.progress.failed, 1);
      expect(writer.metadata('x_complete'), '0');
    },
  );

  test('a permanent failure is not retried', () async {
    final FakeTileFetcher fetcher = FakeTileFetcher(
      (Uri uri, int attempt) =>
          const TileFailure(retryable: false, reason: 'HTTP 403'),
    );
    final DownloadResult result = await run(downloader(fetcher));
    expect(result.progress.failed, total);
    expect(fetcher.calls, hasLength(total));
  });

  test('cancelling stops the run and a later run finishes it', () async {
    final FakeTileFetcher fetcher = FakeTileFetcher();
    final TileDownloader d = downloader(fetcher, concurrency: 1);
    final CancellationToken token = CancellationToken();
    final DownloadResult first = await run(
      d,
      cancel: token,
      onProgress: (DownloadProgress p) {
        if (p.processed == 1) token.cancel();
      },
    );
    expect(first.outcome, DownloadOutcome.cancelled);
    final DownloadResult second = await run(d);
    expect(second.outcome, DownloadOutcome.complete);
    expect(writer.tileCount, total);
  });

  test('source without offline flag is refused before any fetch', () async {
    final FakeTileFetcher fetcher = FakeTileFetcher();
    const TileSourceConfig notAllowed = TileSourceConfig(
      id: 'x',
      name: 'X',
      urlTemplate: 'https://tiles.example.org/{z}/{x}/{y}.png',
      attribution: '© X',
    );
    await expectLater(
      run(downloader(fetcher), source: notAllowed),
      throwsA(isA<OfflinePolicyViolation>()),
    );
    expect(fetcher.calls, isEmpty);
  });

  test(
    'OSM tile servers refused even when marked as allowing offline',
    () async {
      final FakeTileFetcher fetcher = FakeTileFetcher();
      const TileSourceConfig osm = TileSourceConfig(
        id: 'osm',
        name: 'OSM',
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        attribution: '© OpenStreetMap contributors',
        allowsOfflineDownload: true,
      );
      await expectLater(
        run(downloader(fetcher), source: osm),
        throwsA(isA<OfflinePolicyViolation>()),
      );
      expect(fetcher.calls, isEmpty);
    },
  );

  test('too-large region is refused before any fetch', () async {
    final FakeTileFetcher fetcher = FakeTileFetcher();
    await expectLater(
      run(downloader(fetcher, maxTiles: total - 1)),
      throwsA(isA<TooManyTilesException>()),
    );
    expect(fetcher.calls, isEmpty);
  });

  test('parallel downloads never exceed configured concurrency', () async {
    final FakeTileFetcher fetcher = FakeTileFetcher();
    await run(downloader(fetcher));
    expect(fetcher.maxConcurrent, lessThanOrEqualTo(2));
    expect(fetcher.maxConcurrent, greaterThanOrEqualTo(1));
  });
}
