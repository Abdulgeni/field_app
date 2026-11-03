import 'package:field_app/domain/geo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tile coordinates of well-known points', () {
    expect(tileXFor(0, 0), 0);
    expect(tileYFor(0, 0), 0);
    expect(tileXFor(0, 1), 1);
    expect(tileYFor(0, 1), 1);
    expect(tileXFor(-179.9, 1), 0);
    expect(tileYFor(80, 1), 0);
  });

  test('the TMS row is the XYZ row flipped', () {
    expect(const TileCoord(3, 2, 1).tmsRow, 6);
    expect(const TileCoord(0, 0, 0).tmsRow, 0);
    expect(const TileCoord(1, 0, 0).tmsRow, 1);
  });

  test('tile coordinates have value equality', () {
    expect(const TileCoord(2, 1, 1), const TileCoord(2, 1, 1));
    expect(const TileCoord(2, 1, 1), isNot(const TileCoord(2, 1, 2)));
  });

  test('the world at zoom 0 is one tile and at zoom 1 is four', () {
    final GeoBounds world = GeoBounds(
      south: -85,
      west: -180,
      north: 85,
      east: 180,
    );
    expect(countTiles(world, 0, 0), 1);
    expect(countTiles(world, 1, 1), 4);
    expect(countTiles(world, 0, 1), 5);
  });

  test('tilesFor yields exactly countTiles tiles', () {
    final GeoBounds bounds = GeoBounds.around(GeoPoint(9.0, 38.75), 2);
    final List<TileCoord> tiles = tilesFor(bounds, 12, 14).toList();
    expect(tiles.length, countTiles(bounds, 12, 14));
    expect(tiles.first.z, 12);
    expect(tiles.last.z, 14);
  });

  test('bounds around a point are centered and sized by the radius', () {
    final GeoBounds bounds = GeoBounds.around(GeoPoint(9.0, 38.75), 5);
    expect(bounds.north - bounds.south, closeTo(0.0899, 0.001));
    expect(bounds.center.lat, closeTo(9.0, 1e-9));
  });

  test('invalid points and bounds are rejected', () {
    expect(() => GeoPoint(91, 0), throwsArgumentError);
    expect(() => GeoPoint(0, 181), throwsArgumentError);
    expect(
      () => GeoBounds(south: 10, west: 0, north: 10, east: 1),
      throwsArgumentError,
    );
    expect(() => GeoBounds.around(GeoPoint(0, 0), 0), throwsArgumentError);
  });

  test('region plan counts tiles and estimates size', () {
    final RegionPlan plan = RegionPlan(
      bounds: GeoBounds.around(GeoPoint(9.0, 38.75), 1),
      minZoom: 14,
      maxZoom: 15,
    );
    expect(plan.tileCount, greaterThan(2));
    expect(plan.estimatedBytes, plan.tileCount * averageTileBytes);
  });

  test('region plan refuses too many tiles and invalid zoom ranges', () {
    final GeoBounds bounds = GeoBounds.around(GeoPoint(9.0, 38.75), 50);
    expect(
      () => RegionPlan(bounds: bounds, minZoom: 10, maxZoom: 16),
      throwsA(isA<TooManyTilesException>()),
    );
    expect(
      () => RegionPlan(bounds: bounds, minZoom: 12, maxZoom: 10),
      throwsArgumentError,
    );
  });
}
