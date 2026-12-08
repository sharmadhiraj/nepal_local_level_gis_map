import 'package:material_ui/material_ui.dart';
import 'package:nepal_local_level_gis_map/models/local_level.dart';
import 'package:nepal_local_level_gis_map/models/local_level_type.dart';
import 'package:nepal_local_level_gis_map/models/map_coloring.dart';
import 'package:nepal_local_level_gis_map/models/province.dart';

class MapLegend extends StatelessWidget {
  const MapLegend({required this.localLevels, required this.coloring, required this.onColoringChanged, super.key});

  final List<LocalLevel> localLevels;
  final MapColoring coloring;
  final ValueChanged<MapColoring> onColoringChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildColoringPicker(),
            const SizedBox(height: 8),
            Wrap(spacing: 12, runSpacing: 4, children: _buildEntries()),
          ],
        ),
      ),
    );
  }

  Widget _buildColoringPicker() {
    return Semantics(
      label: "Color the map by",
      child: SegmentedButton<MapColoring>(
        showSelectedIcon: false,
        segments: [
          for (final option in MapColoring.values)
            ButtonSegment(value: option, label: Text("By ${option.label.toLowerCase()}")),
        ],
        selected: {coloring},
        onSelectionChanged: (selection) => onColoringChanged(selection.single),
      ),
    );
  }

  List<Widget> _buildEntries() {
    return switch (coloring) {
      MapColoring.province => [
        for (final province in Province.values)
          _buildEntry(province.label, province.color, localLevels.where((level) => level.province == province).length),
      ],
      MapColoring.type => [
        for (final category in LocalLevelCategory.values)
          _buildEntry(
            category.label,
            category.color,
            localLevels.where((level) => level.type.category == category).length,
          ),
      ],
    };
  }

  Widget _buildEntry(String label, Color color, int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, color: color),
        const SizedBox(width: 6),
        Flexible(child: Text("$label ($count)")),
      ],
    );
  }
}
