import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:nepal_local_level_gis_map/data/local_levels_loader.dart';
import 'package:nepal_local_level_gis_map/features/map/local_level_search_delegate.dart';
import 'package:nepal_local_level_gis_map/features/map/widgets/local_level_details_card.dart';
import 'package:nepal_local_level_gis_map/features/map/widgets/map_legend.dart';
import 'package:nepal_local_level_gis_map/models/local_level.dart';
import 'package:nepal_local_level_gis_map/models/map_coloring.dart';
import 'package:url_launcher/url_launcher.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({required this.title, this.bundle, super.key});

  final String title;

  /// Asset bundle to read the shapefile from; the root bundle when null.
  final AssetBundle? bundle;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static final _nepalBounds = LatLngBounds(const LatLng(26.35, 80.06), const LatLng(30.47, 88.2));

  /// Keeps a fitted local level above the details card and legend at the bottom.
  static const _selectionPadding = EdgeInsets.fromLTRB(32, 32, 32, 320);
  static final _osmCopyright = Uri.parse("https://www.openstreetmap.org/copyright");
  static final _boundariesSource = Uri.parse("https://github.com/openknowledgenp/localboundaries");

  final _mapController = MapController();
  final _hitNotifier = LayerHitNotifier<LocalLevel>(null);
  late final Future<List<LocalLevel>> _localLevels = loadLocalLevels(widget.bundle ?? rootBundle);

  MapColoring _coloring = MapColoring.province;
  LocalLevel? _selected;
  List<Polygon<LocalLevel>>? _polygons;

  @override
  void dispose() {
    _hitNotifier.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<LocalLevel>>(
      future: _localLevels,
      builder: (context, snapshot) => Scaffold(
        appBar: _buildAppBar(snapshot.data),
        body: Stack(
          children: [
            _buildMap(snapshot.data ?? const []),
            if (snapshot.connectionState != ConnectionState.done) const LinearProgressIndicator(),
            if (snapshot.hasError) _buildError(snapshot.error),
            if (snapshot.data case final localLevels?) _buildPanel(localLevels),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar(List<LocalLevel>? localLevels) {
    return AppBar(
      title: Text(widget.title),
      actions: [
        if (localLevels != null)
          IconButton(
            tooltip: "Search local levels",
            icon: const Icon(Icons.search),
            onPressed: () => _search(localLevels),
          ),
      ],
    );
  }

  Widget _buildMap(List<LocalLevel> localLevels) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCameraFit: CameraFit.bounds(bounds: _nepalBounds, padding: const EdgeInsets.fromLTRB(24, 24, 24, 200)),
        minZoom: 5,
        maxZoom: 16,
        onTap: (_, _) => _select(null),
      ),
      children: [
        TileLayer(
          urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
          userAgentPackageName: "com.sharmadhiraj.nepal_local_level_gis_map",
        ),
        Semantics(
          label: "Local level boundaries, tap one to see its details",
          child: GestureDetector(
            onTap: () => _select(_hitNotifier.value?.hitValues.firstOrNull),
            child: PolygonLayer<LocalLevel>(hitNotifier: _hitNotifier, polygons: _polygonsFor(localLevels)),
          ),
        ),
        if (_selected case final selected?) PolygonLayer(polygons: _highlightFor(selected)),
        _buildAttribution(),
      ],
    );
  }

  Widget _buildAttribution() {
    return ExpandableAttributionLayer(
      alignment: Alignment.topRight,
      backgroundColor: Theme.of(context).colorScheme.surface,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      expandedBuilder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSourceLink("© OpenStreetMap contributors", _osmCopyright),
          _buildSourceLink("Boundaries © Open Knowledge Nepal (CC BY 4.0)", _boundariesSource),
        ],
      ),
    );
  }

  Widget _buildSourceLink(String label, Uri source) {
    return TextButton(
      onPressed: () => launchUrl(source),
      child: Text(label, semanticsLabel: "Open source: $label"),
    );
  }

  Widget _buildPanel(List<LocalLevel> localLevels) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: Alignment.bottomRight,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 420, maxHeight: constraints.maxHeight * 0.6),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_selected case final selected?)
                    LocalLevelDetailsCard(localLevel: selected, onClose: () => _select(null)),
                  MapLegend(localLevels: localLevels, coloring: _coloring, onColoringChanged: _changeColoring),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildError(Object? error) {
    return Center(
      child: Card(
        child: Padding(padding: const EdgeInsets.all(16), child: Text("Could not read the boundaries: $error")),
      ),
    );
  }

  List<Polygon<LocalLevel>> _polygonsFor(List<LocalLevel> localLevels) {
    if (localLevels.isEmpty) return const [];
    return _polygons ??= [
      for (final localLevel in localLevels)
        for (final rings in localLevel.shapes)
          Polygon<LocalLevel>(
            points: rings.first,
            holePointsList: rings.skip(1).toList(),
            color: localLevel.colorFor(_coloring).withValues(alpha: 0.3),
            borderColor: localLevel.colorFor(_coloring),
            borderStrokeWidth: 0.8,
            hitValue: localLevel,
          ),
    ];
  }

  List<Polygon> _highlightFor(LocalLevel localLevel) {
    final Color color = Theme.of(context).colorScheme.primary;
    return [
      for (final rings in localLevel.shapes)
        Polygon(
          points: rings.first,
          holePointsList: rings.skip(1).toList(),
          color: color.withValues(alpha: 0.35),
          borderColor: color,
          borderStrokeWidth: 3,
        ),
    ];
  }

  void _select(LocalLevel? localLevel) => setState(() => _selected = localLevel);

  void _changeColoring(MapColoring coloring) => setState(() {
    _coloring = coloring;
    _polygons = null;
  });

  Future<void> _search(List<LocalLevel> localLevels) async {
    final LocalLevel? localLevel = await showSearch<LocalLevel?>(
      context: context,
      delegate: LocalLevelSearchDelegate(localLevels),
    );
    if (localLevel == null) return;
    _select(localLevel);
    _mapController.fitCamera(CameraFit.bounds(bounds: localLevel.bounds, padding: _selectionPadding));
  }
}
