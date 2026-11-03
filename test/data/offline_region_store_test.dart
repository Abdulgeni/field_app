import 'dart:io';

import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/data/maps/offline_region_store.dart';
import 'package:field_app/data/maps/region_download_service.dart';
import 'package:field_app/data/maps/tile_downloader.dart';
import 'package:field_app/data/maps/tile_fetcher.dart';
import 'package:field_app/domain/tile_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/map_fakes.dart';

void main() {
  late Directory dir;
  late OfflineRegionStore store;
  late ManualClock clock;

  setUp(() {
    dir = makeTempDir();
    store = OfflineRegionStore(root: () async => Directory('${dir.path}/maps'));
    clock = ManualClock(DateTime.utc(2026, 10, 30, 9));
  });

  RegionDownloadService service(FakeTileFetcher fetcher) {
    return RegionDownloadService(
      store: store,
      downloader: TileDownloader(fetcher: fetcher, wait: (Duration d) async {}),
      clock: clock,
      ids: SequentialIdGenerator(prefix: 'r'),
    );
  }

  Future<RegionDownloadResult> download(
    RegionDownloadService s, {
    String name = 'Field site',
    String? resume,
    TileSourceConfig source = testSource,
  }) {
    return s.download(
      source: source,
      name: name,
      bounds: tinyBounds(),
      minZoom: 14,
      maxZoom: 15,
      resumeRegionId: resume,
    );
  }

  test('a download creates a listed, complete region with metadata', () async {
    final RegionDownloadResult result = await download(
      service(FakeTileFetcher()),
    );
    final List<OfflineRegion> regions = await store.list();
    expect(result.result.outcome, DownloadOutcome.complete);
    expect(regions, hasLength(1));
    final OfflineRegion region = regions.single;
    expect(region.id, result.regionId);
    expect(region.name, 'Field site');
    expect(region.complete, isTrue);
    expect(region.minZoom, 14);
    expect(region.maxZoom, 15);
    expect(region.attribution, '© Example');
    expect(region.createdAt, DateTime.utc(2026, 10, 30, 9));
  });

  test('a refused download leaves no file behind', () async {
    final FakeTileFetcher fetcher = FakeTileFetcher();
    const TileSourceConfig osm = TileSourceConfig(
      id: 'osm',
      name: 'OSM',
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      attribution: '© OpenStreetMap contributors',
      allowsOfflineDownload: true,
    );
    await expectLater(
      download(service(fetcher), source: osm),
      throwsA(isA<OfflinePolicyViolation>()),
    );
    expect(await store.list(), isEmpty);
    expect(fetcher.calls, isEmpty);
  });

  test(
    'a run with failures is listed as incomplete; resuming finishes it',
    () async {
      bool failing = true;
      final FakeTileFetcher fetcher = FakeTileFetcher(
        (Uri uri, int attempt) => failing
            ? const TileFailure(retryable: false, reason: 'HTTP 403')
            : okTile(),
      );
      final RegionDownloadService s = service(fetcher);
      final RegionDownloadResult first = await download(s);
      expect(first.result.outcome, DownloadOutcome.incomplete);
      expect((await store.list()).single.complete, isFalse);
      failing = false;
      final RegionDownloadResult second = await download(
        s,
        resume: first.regionId,
      );
      expect(second.regionId, first.regionId);
      expect((await store.list()).single.complete, isTrue);
    },
  );

  test(
    'regions are listed by name; non-map and corrupt files are ignored',
    () async {
      final RegionDownloadService s = service(FakeTileFetcher());
      await download(s, name: 'Zulu');
      await download(s, name: 'alpha');
      File('${dir.path}/maps/notes.txt').writeAsStringSync('hello');
      File('${dir.path}/maps/broken.mbtiles')
          .writeAsStringSync('not a database');
      final List<OfflineRegion> regions = await store.list();
      expect(regions.map((OfflineRegion r) => r.name).toList(), [
        'alpha',
        'Zulu',
      ]);
    },
  );

  test('delete removes the file and reports whether it existed', () async {
    final RegionDownloadResult result = await download(
      service(FakeTileFetcher()),
    );
    expect(await store.delete(result.regionId), isTrue);
    expect(await store.delete(result.regionId), isFalse);
    expect(await store.list(), isEmpty);
  });

  test('unsafe region ids are rejected', () async {
    for (final String id in <String>['../x', 'a/b', '', 'a b']) {
      await expectLater(store.fileFor(id), throwsArgumentError, reason: id);
    }
  });

  test('an empty or missing folder lists nothing', () async {
    expect(await store.list(), isEmpty);
  });
}
