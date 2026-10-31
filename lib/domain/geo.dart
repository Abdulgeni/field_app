import 'dart:math' as math;

const double maxMercatorLatitude = 85.05112878;
const int maxSupportedZoom = 22;
const int averageTileBytes = 20 * 1024;
const int defaultMaxTilesPerRegion = 5000;

/// A point on Earth.
///
/// Contains location data: never log it, no revealing toString.
final class GeoPoint {
  GeoPoint(this.lat, this.lng) {
    if (!lat.isFinite || lat < -90 || lat > 90) {
      throw ArgumentError('latitude out of range');
    }
    if (!lng.isFinite || lng < -180 || lng > 180) {
      throw ArgumentError('longitude out of range');
    }
  }

  final double lat;
  final double lng;
}

double _checkLat(double value) {
  if (!value.isFinite || value < -90 || value > 90) {
    throw ArgumentError('latitude out of range');
  }
  return math.max(-maxMercatorLatitude, math.min(maxMercatorLatitude, value));
}

double _checkLng(double value) {
  if (!value.isFinite || value < -180 || value > 180) {
    throw ArgumentError('longitude out of range');
  }
  return value;
}

/// A rectangle on the map.
final class GeoBounds {
  GeoBounds({
    required double south,
    required double west,
    required double north,
    required double east,
  })  : south = _checkLat(south),
        west = _checkLng(west),
        north = _checkLat(north),
        east = _checkLng(east) {
    if (this.south >= this.north) {
      throw ArgumentError('south must be below north');
    }
    if (this.west >= this.east) {
      throw ArgumentError('west must be left of east');
    }
  }

  factory GeoBounds.around(GeoPoint center, double radiusKm) {
    if (!radiusKm.isFinite || radiusKm <= 0 || radiusKm > 200) {
      throw ArgumentError('radius out of range');
    }
    const double kmPerDegree = 111.32;
    final double dLat = radiusKm / kmPerDegree;
    final double cosLat = math.max(0.01, math.cos(center.lat * math.pi / 180));
    final double dLng = radiusKm / (kmPerDegree * cosLat);
    return GeoBounds(
      south: math.max(-90.0, center.lat - dLat),
      north: math.min(90.0, center.lat + dLat),
      west: math.max(-180.0, center.lng - dLng),
      east: math.min(180.0, center.lng + dLng),
    );
  }

  final double south;
  final double west;
  final double north;
  final double east;

  GeoPoint get center => GeoPoint((south + north) / 2, (west + east) / 2);
}

/// One map tile: zoom, column and XYZ row.
final class TileCoord {
  const TileCoord(this.z, this.x, this.y);
  final int z;
  final int x;
  final int y;

  int get tmsRow => (1 << z) - 1 - y;

  @override
  bool operator ==(Object other) =>
      other is TileCoord && other.z == z && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(z, x, y);

  @override
  String toString() => '$z/$x/$y';
}

int tileXFor(double lng, int zoom) {
  final int n = 1 << zoom;
  final int x = ((lng + 180.0) / 360.0 * n).floor();
  return math.min(math.max(x, 0), n - 1);
}

int tileYFor(double lat, int zoom) {
  final int n = 1 << zoom;
  final double rad = lat * math.pi / 180.0;
  final double y =
      (1.0 - math.log(math.tan(rad) + 1.0 / math.cos(rad)) / math.pi) / 2.0 * n;
  return math.min(math.max(y.floor(), 0), n - 1);
}

({int xMin, int xMax, int yMin, int yMax}) tileRange(
  GeoBounds bounds,
  int zoom,
) {
  return (
    xMin: tileXFor(bounds.west, zoom),
    xMax: tileXFor(bounds.east, zoom),
    yMin: tileYFor(bounds.north, zoom),
    yMax: tileYFor(bounds.south, zoom),
  );
}

int countTiles(GeoBounds bounds, int minZoom, int maxZoom) {
  int total = 0;
  for (int z = minZoom; z <= maxZoom; z++) {
    final r = tileRange(bounds, z);
    total += (r.xMax - r.xMin + 1) * (r.yMax - r.yMin + 1);
  }
  return total;
}

Iterable<TileCoord> tilesFor(
  GeoBounds bounds,
  int minZoom,
  int maxZoom,
) sync* {
  for (int z = minZoom; z <= maxZoom; z++) {
    final r = tileRange(bounds, z);
    for (int x = r.xMin; x <= r.xMax; x++) {
      for (int y = r.yMin; y <= r.yMax; y++) {
        yield TileCoord(z, x, y);
      }
    }
  }
}

/// Thrown when a region would need more tiles than allowed.
final class TooManyTilesException implements Exception {
  const TooManyTilesException(this.tileCount, this.maxTiles);
  final int tileCount;
  final int maxTiles;
  @override
  String toString() => 'TooManyTilesException: $tileCount > $maxTiles tiles';
}

/// A validated download plan: bounds, zoom range and tile count.
final class RegionPlan {
  RegionPlan._(this.bounds, this.minZoom, this.maxZoom, this.tileCount);

  factory RegionPlan({
    required GeoBounds bounds,
    required int minZoom,
    required int maxZoom,
    int maxTiles = defaultMaxTilesPerRegion,
  }) {
    if (minZoom < 0 || maxZoom > maxSupportedZoom || minZoom > maxZoom) {
      throw ArgumentError('invalid zoom range');
    }
    final int count = countTiles(bounds, minZoom, maxZoom);
    if (count > maxTiles) {
      throw TooManyTilesException(count, maxTiles);
    }
    return RegionPlan._(bounds, minZoom, maxZoom, count);
  }

  final GeoBounds bounds;
  final int minZoom;
  final int maxZoom;
  final int tileCount;

  int get estimatedBytes => tileCount * averageTileBytes;

  Iterable<TileCoord> get tiles => tilesFor(bounds, minZoom, maxZoom);
}
