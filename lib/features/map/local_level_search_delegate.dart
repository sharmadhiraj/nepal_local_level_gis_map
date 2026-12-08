import 'package:material_ui/material_ui.dart';
import 'package:nepal_local_level_gis_map/models/local_level.dart';

class LocalLevelSearchDelegate extends SearchDelegate<LocalLevel?> {
  LocalLevelSearchDelegate(this.localLevels) : super(searchFieldLabel: "Local level or district");

  final List<LocalLevel> localLevels;

  @override
  List<Widget> buildActions(BuildContext context) => [
    if (query.isNotEmpty)
      IconButton(tooltip: "Clear search", icon: const Icon(Icons.clear), onPressed: () => query = ""),
  ];

  @override
  Widget buildLeading(BuildContext context) => const BackButton();

  @override
  Widget buildResults(BuildContext context) => _buildMatches();

  @override
  Widget buildSuggestions(BuildContext context) => _buildMatches();

  Widget _buildMatches() {
    final List<LocalLevel> matches = query.trim().isEmpty
        ? localLevels
        : localLevels.where((level) => level.matches(query)).toList();
    if (matches.isEmpty) {
      return const Center(child: Text("No local level or district matches"));
    }
    return ListView.builder(
      itemCount: matches.length,
      itemBuilder: (context, index) => _buildTile(context, matches[index]),
    );
  }

  Widget _buildTile(BuildContext context, LocalLevel localLevel) {
    return Semantics(
      button: true,
      label: "Show ${localLevel.name} on the map",
      child: ListTile(
        title: Text(localLevel.name),
        subtitle: Text(localLevel.summary),
        onTap: () => close(context, localLevel),
      ),
    );
  }
}
