import 'dart:async';
import 'dart:math' as math;

import 'package:field_app/app/map_providers.dart';
import 'package:field_app/data/maps/offline_region_store.dart';
import 'package:field_app/data/maps/region_download_service.dart';
import 'package:field_app/data/maps/tile_downloader.dart';
import 'package:field_app/domain/geo.dart';
import 'package:field_app/domain/tile_source.dart';
import 'package:field_app/features/common/skeleton.dart';
import 'package:field_app/features/media/media_attachments_section.dart'
    show formatBytes;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const int regionMinZoom = 10;

/// The offline map areas: what is downloaded, how big, and whether
/// complete, with a way to download/resume/delete.
class OfflineRegionsPage extends ConsumerStatefulWidget {
  const OfflineRegionsPage({super.key});

  @override
  ConsumerState<OfflineRegionsPage> createState() =>
      _OfflineRegionsPageState();
}

class _OfflineRegionsPageState extends ConsumerState<OfflineRegionsPage> {
  CancellationToken? _cancel;
  DownloadProgress? _progress;
  String? _busyName;

  bool get _busy => _cancel != null;

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _newArea(TileSourceConfig source) async {
    try {
      source.assertOfflineAllowed();
    } on OfflinePolicyViolation catch (violation) {
      _message(violation.reason);
      return;
    }
    final _AreaRequest? request = await showDialog<_AreaRequest>(
      context: context,
      builder: (BuildContext context) => _DownloadAreaDialog(source: source),
    );
    if (request == null || !mounted) return;
    await _run(source,
        name: request.name,
        bounds: request.bounds,
        minZoom: request.minZoom,
        maxZoom: request.maxZoom);
  }

  Future<void> _run(
    TileSourceConfig source, {
    required String name,
    required GeoBounds bounds,
    required int minZoom,
    required int maxZoom,
    String? resumeId,
  }) async {
    final CancellationToken token = CancellationToken();
    setState(() {
      _cancel = token;
      _progress = null;
      _busyName = name;
    });
    String message;
    try {
      final RegionDownloadResult result =
          await ref.read(regionDownloadServiceProvider).download(
                source: source,
                name: name,
                bounds: bounds,
                minZoom: minZoom,
                maxZoom: maxZoom,
                resumeRegionId: resumeId,
                cancel: token,
                onProgress: (DownloadProgress progress) {
                  if (mounted) setState(() => _progress = progress);
                },
              );
      switch (result.result.outcome) {
        case DownloadOutcome.complete:
          message = 'Map area downloaded';
        case DownloadOutcome.cancelled:
          message = 'Download stopped. You can resume it later.';
        case DownloadOutcome.incomplete:
          message = 'Some tiles could not be downloaded. Tap Resume to retry.';
      }
    } on OfflinePolicyViolation catch (violation) {
      message = violation.reason;
    } on TooManyTilesException {
      message = 'That area is too large. Choose a smaller radius or zoom.';
    } on TileSourceException {
      message = 'The map source is not configured correctly.';
    } on Object {
      message = 'The download failed.';
    }
    ref.invalidate(offlineRegionsProvider);
    if (!mounted) return;
    setState(() {
      _cancel = null;
      _progress = null;
      _busyName = null;
    });
    _message(message);
  }

  Future<void> _delete(OfflineRegion region) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Delete this map area?'),
        content: Text('"${region.name}" will be removed from this device.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(deleteOfflineRegionProvider)(region.id);
    ref.invalidate(offlineRegionsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final TileSourceConfig? source = ref.watch(tileSourceProvider);
    if (source == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Offline maps')),
        body: const EmptyState(
          icon: Icons.map_outlined,
          title: "Maps aren't set up",
          message: 'This build has no map source configured.',
        ),
      );
    }
    final AsyncValue<List<OfflineRegion>> regions =
        ref.watch(offlineRegionsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Offline maps')),
      body: Column(
        children: <Widget>[
          if (_busy)
            _ProgressCard(
              name: _busyName ?? '',
              progress: _progress,
              onCancel: () => _cancel?.cancel(),
            ),
          Expanded(
            child: regions.when(
              loading: () => const SkeletonList(count: 3),
              error: (Object error, StackTrace stack) => const EmptyState(
                icon: Icons.error_outline,
                title: "Couldn't load map areas",
                message: 'Go back and try again.',
              ),
              data: (List<OfflineRegion> list) {
                if (list.isEmpty) {
                  return const EmptyState(
                    icon: Icons.download_for_offline_outlined,
                    title: 'No offline areas yet',
                    message: 'Download the area you will work in while you '
                        'have a connection, so the map works without one.',
                  );
                }
                return ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const Divider(height: 1),
                  itemBuilder: (BuildContext context, int index) {
                    final OfflineRegion region = list[index];
                    return _RegionTile(
                      region: region,
                      busy: _busy,
                      onResume: () => unawaited(_run(
                        source,
                        name: region.name,
                        bounds: region.bounds,
                        minZoom: region.minZoom,
                        maxZoom: region.maxZoom,
                        resumeId: region.id,
                      )),
                      onDelete: () => unawaited(_delete(region)),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _busy
          ? null
          : FloatingActionButton.extended(
              onPressed: () => unawaited(_newArea(source)),
              icon: const Icon(Icons.download),
              label: const Text('Download area'),
            ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.name,
    required this.progress,
    required this.onCancel,
  });
  final String name;
  final DownloadProgress? progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final DownloadProgress? p = progress;
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Downloading "$name"'),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: p?.fraction),
            const SizedBox(height: 8),
            Text(
              p == null ? 'Starting…' : '${p.processed} of ${p.total} tiles',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: onCancel, child: const Text('Stop')),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegionTile extends StatelessWidget {
  const _RegionTile({
    required this.region,
    required this.busy,
    required this.onResume,
    required this.onDelete,
  });
  final OfflineRegion region;
  final bool busy;
  final VoidCallback onResume;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListTile(
      minVerticalPadding: 12,
      leading: Icon(
        region.complete ? Icons.check_circle_outline : Icons.pending_outlined,
        color: region.complete
            ? theme.colorScheme.primary
            : theme.colorScheme.outline,
      ),
      title: Text(region.name),
      subtitle: Text(
        '${region.complete ? 'Complete' : 'Incomplete'} · '
        'zoom ${region.minZoom}–${region.maxZoom} · '
        '${formatBytes(region.bytes)}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!region.complete)
            TextButton(
              onPressed: busy ? null : onResume,
              child: const Text('Resume'),
            ),
          IconButton(
            tooltip: 'Delete area',
            icon: const Icon(Icons.delete_outline),
            onPressed: busy ? null : onDelete,
          ),
        ],
      ),
    );
  }
}

class _AreaRequest {
  const _AreaRequest({
    required this.name,
    required this.bounds,
    required this.minZoom,
    required this.maxZoom,
  });
  final String name;
  final GeoBounds bounds;
  final int minZoom;
  final int maxZoom;
}

class _DownloadAreaDialog extends ConsumerStatefulWidget {
  const _DownloadAreaDialog({required this.source});
  final TileSourceConfig source;

  @override
  ConsumerState<_DownloadAreaDialog> createState() =>
      _DownloadAreaDialogState();
}

class _DownloadAreaDialogState extends ConsumerState<_DownloadAreaDialog> {
  static const List<double> _radii = <double>[1, 2, 5, 10];
  final TextEditingController _name = TextEditingController();
  double _radiusKm = 2;
  late int _maxZoom = _zoomOptions.last;
  GeoPoint? _center;
  bool _locating = false;
  String? _note;

  List<int> get _zoomOptions {
    final List<int> options = <int>[13, 14, 15, 16]
        .where((int z) => z <= widget.source.maxZoom && z >= regionMinZoom)
        .toList();
    return options.isEmpty ? <int>[widget.source.maxZoom] : options;
  }

  int get _minZoom => math.max(
        widget.source.minZoom,
        math.min(regionMinZoom, _maxZoom),
      );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _useMyLocation() async {
    setState(() {
      _locating = true;
      _note = null;
    });
    // Location is intentionally not wired on this build; the provider
    // throws, so we catch and report unavailable.
    try {
      final _ = await ref.read(locateProvider)();
    } on Object {
      if (!mounted) return;
      setState(() {
        _locating = false;
        _note = 'Location unavailable on this build.';
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _locating = false;
      _note = 'Location unavailable on this build.';
    });
  }

  ({RegionPlan? plan, String? problem}) _plan() {
    final GeoPoint? center = _center;
    if (center == null) return (plan: null, problem: null);
    try {
      return (
        plan: RegionPlan(
          bounds: GeoBounds.around(center, _radiusKm),
          minZoom: _minZoom,
          maxZoom: _maxZoom,
        ),
        problem: null,
      );
    } on TooManyTilesException {
      return (plan: null, problem: 'Too large. Choose a smaller area.');
    } on Object {
      return (plan: null, problem: 'That area is not valid.');
    }
  }

  void _submit(RegionPlan plan) {
    final String typed = _name.text.trim();
    Navigator.of(context).pop(
      _AreaRequest(
        name: typed.isEmpty ? 'Map area' : typed,
        bounds: plan.bounds,
        minZoom: plan.minZoom,
        maxZoom: plan.maxZoom,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ({RegionPlan? plan, String? problem}) planned = _plan();
    final RegionPlan? plan = planned.plan;
    return AlertDialog(
      title: const Text('Download map area'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _locating ? null : () => unawaited(_useMyLocation()),
              icon: const Icon(Icons.my_location),
              label: const Text('Use my location'),
            ),
            if (_note != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(_note ?? '',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            DropdownButtonFormField<double>(
              initialValue: _radiusKm,
              decoration: const InputDecoration(labelText: 'Radius'),
              items: <DropdownMenuItem<double>>[
                for (final double km in _radii)
                  DropdownMenuItem<double>(
                    value: km,
                    child: Text('${km.toStringAsFixed(0)} km'),
                  ),
              ],
              onChanged: (double? value) =>
                  setState(() => _radiusKm = value ?? _radiusKm),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _maxZoom,
              decoration:
                  const InputDecoration(labelText: 'Detail (max zoom)'),
              items: <DropdownMenuItem<int>>[
                for (final int z in _zoomOptions)
                  DropdownMenuItem<int>(value: z, child: Text('$z')),
              ],
              onChanged: (int? value) =>
                  setState(() => _maxZoom = value ?? _maxZoom),
            ),
            const SizedBox(height: 12),
            Text(
              plan != null
                  ? 'About ${plan.tileCount} tiles '
                      '(~${formatBytes(plan.estimatedBytes)})'
                  : (planned.problem ??
                      'Set your location to see the size.'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: plan == null ? null : () => _submit(plan),
          child: const Text('Download'),
        ),
      ],
    );
  }
}
