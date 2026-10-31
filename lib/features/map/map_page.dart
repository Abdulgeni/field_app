import 'dart:async';

import 'package:field_app/app/map_providers.dart';
import 'package:field_app/app/routes.dart';
import 'package:field_app/data/location/location_service.dart';
import 'package:field_app/data/maps/map_style.dart';
import 'package:field_app/data/maps/offline_region_store.dart';
import 'package:field_app/domain/geo.dart';
import 'package:field_app/domain/tile_source.dart';
import 'package:field_app/features/common/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maplibre_gl/maplibre_gl.dart' hide OfflineRegion;

/// The map: online source or a downloaded offline area.
///
/// Tile attribution is always shown (licence requirement). Location is
/// requested only when the user taps the button.
class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  static const String _online = 'online';
  MapLibreMapController? _controller;
  String _selected = _online;
  bool _locating = false;

  void _message(String text, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text), action: action));
  }

  Future<void> _locate() async {
    if (_locating) return;
    setState(() => _locating = true);
    LocationResult result;
    try {
      result = await ref.read(locateProvider)();
    } on Object {
      result = const LocationUnavailable();
    }
    if (!mounted) return;
    setState(() => _locating = false);
    switch (result) {
      case LocationFix(:final double lat, :final double lng):
        await _controller?.animateCamera(
          CameraUpdate.newLatLngZoom(LatLng(lat, lng), 15),
        );
      case LocationDenied(:final bool permanent):
        _message(
          permanent
              ? 'Location is blocked. Enable it in system settings.'
              : 'Location permission was not granted.',
        );
      case LocationServiceOff():
        _message('Turn on location services to use this.');
      case LocationUnavailable():
        _message("Couldn't get your location. Try again outdoors.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final TileSourceConfig? source = ref.watch(tileSourceProvider);
    if (source == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Map')),
        body: const EmptyState(
          icon: Icons.map_outlined,
          title: "Maps aren't set up",
          message: 'This build has no map source configured.',
        ),
      );
    }
    final List<OfflineRegion> regions = ref
        .watch(offlineRegionsProvider)
        .maybeWhen(
          data: (List<OfflineRegion> list) =>
              list.where((OfflineRegion r) => r.complete).toList(),
          orElse: () => const <OfflineRegion>[],
        );
    OfflineRegion? region;
    for (final OfflineRegion candidate in regions) {
      if (candidate.id == _selected) region = candidate;
    }
    final String style = region == null
        ? buildOnlineStyleJson(source)
        : buildOfflineStyleJson(
            mbtilesPath: region.path,
            source: source,
            minZoom: region.minZoom,
            maxZoom: region.maxZoom,
          );
    final GeoPoint? center = region?.bounds.center;
    final String attribution = region == null || region.attribution.isEmpty
        ? source.attribution
        : region.attribution;
    return Scaffold(
      appBar: AppBar(
        title: Text(region?.name ?? 'Map'),
        actions: <Widget>[
          PopupMenuButton<String>(
            tooltip: 'Map source',
            icon: const Icon(Icons.layers_outlined),
            onSelected: (String value) => setState(() => _selected = value),
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              CheckedPopupMenuItem<String>(
                value: _online,
                checked: region == null,
                child: const Text('Online'),
              ),
              for (final OfflineRegion r in regions)
                CheckedPopupMenuItem<String>(
                  value: r.id,
                  checked: region?.id == r.id,
                  child: Text('Offline: ${r.name}'),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Offline areas',
            icon: const Icon(Icons.download_for_offline_outlined),
            onPressed: () =>
                unawaited(context.push<void>(AppRoutes.offlineMaps)),
          ),
        ],
      ),
      body: Stack(
        children: <Widget>[
          MapLibreMap(
            key: ValueKey<String>(style),
            styleString: style,
            initialCameraPosition: CameraPosition(
              target: center == null
                  ? const LatLng(0, 0)
                  : LatLng(center.lat, center.lng),
              zoom: region == null
                  ? 1
                  : (region.minZoom + region.maxZoom) / 2,
            ),
            onMapCreated: (MapLibreMapController controller) =>
                _controller = controller,
          ),
          Positioned(
            left: 8,
            bottom: 8,
            child: Material(
              color: Theme.of(context)
                  .colorScheme
                  .surface
                  .withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  attribution,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'My location',
        onPressed: _locating ? null : () => unawaited(_locate()),
        child: const Icon(Icons.my_location),
      ),
    );
  }
}
