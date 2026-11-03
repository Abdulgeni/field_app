import 'package:field_app/domain/geo.dart';

enum TileFormat { png, jpg, webp }

TileFormat? parseTileFormat(String text) {
  switch (text.trim().toLowerCase()) {
    case 'png':
      return TileFormat.png;
    case 'jpg':
    case 'jpeg':
      return TileFormat.jpg;
    case 'webp':
      return TileFormat.webp;
    default:
      return null;
  }
}

/// Tile hosts whose published policy forbids offline/bulk downloading.
/// Pre-caching from these is always refused, whatever the config says.
const List<String> offlineBlockedHosts = <String>[
  'tile.openstreetmap.org',
  'vector.openstreetmap.org',
];

bool isBlockedForOffline(String host) {
  final String h = host.trim().toLowerCase();
  for (final String blocked in offlineBlockedHosts) {
    if (h == blocked || h.endsWith('.$blocked')) return true;
  }
  return false;
}

/// Thrown when a tile source is configured incorrectly.
final class TileSourceException implements Exception {
  const TileSourceException(this.problems);
  final List<String> problems;
  @override
  String toString() => 'TileSourceException: ${problems.join('; ')}';
}

/// Thrown when downloading a source for offline use is not allowed.
final class OfflinePolicyViolation implements Exception {
  const OfflinePolicyViolation(this.reason);
  final String reason;
  @override
  String toString() => 'OfflinePolicyViolation: $reason';
}

/// Where map tiles come from and under what terms.
///
/// [urlTemplate] may contain an API key and must never be logged.
final class TileSourceConfig {
  const TileSourceConfig({
    required this.id,
    required this.name,
    required this.urlTemplate,
    required this.attribution,
    this.format = TileFormat.png,
    this.tileSize = 256,
    this.minZoom = 0,
    this.maxZoom = 18,
    this.allowsOfflineDownload = false,
  });

  final String id;
  final String name;
  final String urlTemplate;
  final String attribution;
  final TileFormat format;
  final int tileSize;
  final int minZoom;
  final int maxZoom;
  final bool allowsOfflineDownload;

  String get _probe => urlTemplate
      .replaceAll('{z}', '0')
      .replaceAll('{x}', '0')
      .replaceAll('{y}', '0');

  String get host => (Uri.tryParse(_probe)?.host ?? '').toLowerCase();

  List<String> validate() {
    final List<String> problems = <String>[];
    if (id.trim().isEmpty) problems.add('the source needs an id');
    if (name.trim().isEmpty) problems.add('the source needs a name');
    if (attribution.trim().isEmpty) {
      problems.add('attribution text is required');
    }
    for (final String token in <String>['{z}', '{x}', '{y}']) {
      if (!urlTemplate.contains(token)) {
        problems.add('the URL template needs $token');
      }
    }
    if (_probe.contains('{') || _probe.contains('}')) {
      problems.add('the URL template has an unsupported placeholder');
    }
    final Uri? uri = Uri.tryParse(_probe);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      problems.add('the URL must be a valid https address');
    }
    if (tileSize != 256 && tileSize != 512) {
      problems.add('tile size must be 256 or 512');
    }
    if (minZoom < 0 || maxZoom > maxSupportedZoom || minZoom > maxZoom) {
      problems.add('the zoom range is invalid');
    }
    return problems;
  }

  void requireValid() {
    final List<String> problems = validate();
    if (problems.isNotEmpty) throw TileSourceException(problems);
  }

  Uri tileUri(TileCoord tile) {
    return Uri.parse(
      urlTemplate
          .replaceAll('{z}', '${tile.z}')
          .replaceAll('{x}', '${tile.x}')
          .replaceAll('{y}', '${tile.y}'),
    );
  }

  /// Throws [OfflinePolicyViolation] unless offline downloading is allowed.
  void assertOfflineAllowed() {
    if (isBlockedForOffline(host)) {
      throw const OfflinePolicyViolation(
        'This tile provider forbids downloading maps for offline use. '
        'Use self-hosted tiles or a provider that allows it.',
      );
    }
    if (!allowsOfflineDownload) {
      throw const OfflinePolicyViolation(
        'This map source is not marked as allowing offline downloads.',
      );
    }
  }
}

/// Builds a [TileSourceConfig] from build-time settings, or null if
/// invalid. Returns null for an empty URL.
TileSourceConfig? buildTileSource({
  required String url,
  required String attribution,
  String name = 'Map',
  String format = 'png',
  int maxZoom = 18,
  bool offlineOk = false,
}) {
  if (url.isEmpty) return null;
  final TileFormat? parsed = parseTileFormat(format);
  if (parsed == null) return null;
  final TileSourceConfig source = TileSourceConfig(
    id: 'configured',
    name: name,
    urlTemplate: url,
    attribution: attribution,
    format: parsed,
    maxZoom: maxZoom,
    allowsOfflineDownload: offlineOk,
  );
  return source.validate().isEmpty ? source : null;
}
