import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:nepal_local_level_gis_map/models/local_level_type.dart';
import 'package:nepal_local_level_gis_map/models/map_coloring.dart';
import 'package:nepal_local_level_gis_map/models/province.dart';

/// One polygon: the outer ring first, then its holes.
typedef PolygonRings = List<List<LatLng>>;

class LocalLevel {
  const LocalLevel({
    required this.name,
    required this.type,
    required this.district,
    required this.province,
    required this.shapes,
  });

  final String name;
  final LocalLevelType type;
  final String district;
  final Province province;
  final List<PolygonRings> shapes;

  String get summary => "${type.label}, $district, ${province.label}";

  LatLngBounds get bounds => LatLngBounds.fromPoints([for (final rings in shapes) ...rings.first]);

  Color colorFor(MapColoring coloring) => switch (coloring) {
    MapColoring.province => province.color,
    MapColoring.type => type.category.color,
  };

  /// Whether [point] lies inside one of the shapes, outside its holes. Uses the full boundary, not the simplified
  /// one the map draws, so small local levels stay tappable when zoomed out.
  bool contains(LatLng point) {
    if (!bounds.contains(point)) return false;
    return shapes.any(
      (rings) => _ringContains(rings.first, point) && !rings.skip(1).any((hole) => _ringContains(hole, point)),
    );
  }

  /// The local level at [point], or null outside every boundary.
  static LocalLevel? at(List<LocalLevel> localLevels, LatLng point) {
    for (final localLevel in localLevels) {
      if (localLevel.contains(point)) return localLevel;
    }
    return null;
  }

  bool matches(String query) {
    final String needle = query.trim().toLowerCase();
    return name.toLowerCase().contains(needle) || district.toLowerCase().contains(needle);
  }

  /// Groups shapefile features (GeoJSON maps) by name and district, so a local level drawn as two records is one entry.
  static List<LocalLevel> parseFeatures(List<Map<String, dynamic>> features) {
    final grouped = <String, LocalLevel>{};
    for (final feature in features) {
      final Map<String, dynamic> properties = feature["properties"] as Map<String, dynamic>;
      final String name = (properties["GaPa_NaPa"] as String).trim();
      final String district = formatDistrict(properties["DISTRICT"] as String);
      final key = "$name|$district";
      final List<PolygonRings> shapes = _parseShapes(feature["geometry"] as Map<String, dynamic>);
      final LocalLevel? existing = grouped[key];
      grouped[key] = existing == null
          ? LocalLevel(
              name: name,
              type: LocalLevelType.fromSourceName((properties["Type_GN"] as String).trim()),
              district: district,
              province: Province.fromCode((properties["STATE_CODE"] as num).toInt()),
              shapes: shapes,
            )
          : LocalLevel(
              name: name,
              type: existing.type,
              district: district,
              province: existing.province,
              shapes: [...existing.shapes, ...shapes],
            );
    }
    return grouped.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  /// `NAWALPARASI_E` becomes `Nawalparasi East`.
  static String formatDistrict(String sourceName) {
    const suffixes = {"E": "East", "W": "West"};
    return sourceName
        .split("_")
        .map((word) => suffixes[word] ?? "${word[0]}${word.substring(1).toLowerCase()}")
        .join(" ");
  }

  static List<PolygonRings> _parseShapes(Map<String, dynamic> geometry) {
    final coordinates = geometry["coordinates"] as List<dynamic>;
    return switch (geometry["type"]) {
      "Polygon" => [_parseRings(coordinates)],
      "MultiPolygon" => [for (final polygon in coordinates) _parseRings(polygon as List<dynamic>)],
      final Object? type => throw FormatException("Unsupported geometry $type"),
    };
  }

  static bool _ringContains(List<LatLng> ring, LatLng point) {
    bool inside = false;
    for (int current = 0, previous = ring.length - 1; current < ring.length; previous = current++) {
      final LatLng start = ring[current];
      final LatLng end = ring[previous];
      final bool crosses = (start.latitude > point.latitude) != (end.latitude > point.latitude);
      if (crosses &&
          point.longitude <
              (end.longitude - start.longitude) * (point.latitude - start.latitude) / (end.latitude - start.latitude) +
                  start.longitude) {
        inside = !inside;
      }
    }
    return inside;
  }

  static PolygonRings _parseRings(List<dynamic> rings) => [
    for (final ring in rings)
      [
        for (final point in ring as List<dynamic>)
          LatLng(((point as List<dynamic>)[1] as num).toDouble(), (point[0] as num).toDouble()),
      ],
  ];
}
