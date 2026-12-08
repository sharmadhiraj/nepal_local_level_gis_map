# Nepal Local Level GIS Map

Flutter sample: reads assets/local_levels.shp + .dbf (shapefile package) into a tappable, searchable flutter_map map of
Nepal's local levels. Android, iOS (Swift Package Manager), web (GitHub Pages).

## Commands

- `flutter analyze --fatal-infos`, `dart format -l 120 lib test`, `flutter test`
- `flutter build web --base-href "/nepal_local_level_gis_map/"` (Pages deploy runs on push to main)

## Layout

- `lib/data/local_levels_loader.dart`: asset loading and background parsing
- `lib/models/`: LocalLevel (dbf field mapping), LocalLevelType, Province, MapColoring
- `lib/features/map/`: MapScreen, search delegate, details card, legend
- `test/`: parser tests on the real assets, widget tests (path_provider mocked for the tile cache)

## Rules

- Double quotes, Semantics or tooltips on tappable widgets, `const` models.
- Lints are a copy of the flutter_essentials analysis_options.yaml (no plugin dependency in this public sample).
- Keep OSM and CC BY 4.0 attribution visible in the app and README.
