# Nepal Local Level GIS Map

A Flutter sample that reads a real shapefile (`.shp` geometry plus `.dbf` attributes) and turns Nepal's 753 local
levels and 24 protected areas into a map you can tap, search and color.

**Live demo:** https://sharmadhiraj.github.io/nepal_local_level_gis_map/

<img src="screenshots/demo.gif" width="260" alt="Coloring by type, searching Pokhara and tapping a neighbouring rural municipality">

## What it does

- Draws all 777 boundary records from the bundled shapefile on OpenStreetMap tiles with
  [flutter_map](https://pub.dev/packages/flutter_map), including polygon holes.
- Tap a boundary to highlight it and see its name, type, district and province. Taps are matched against the full
  boundary (`LocalLevel.at`), so even the small Kathmandu Valley local levels can be picked when zoomed out.
- Search by local level or district name, and the map zooms to the match.
- Color the map by province (7) or by type: 6 Metropolitan Cities, 11 Sub-Metropolitan Cities, 276 Municipalities,
  460 Rural Municipalities, and 22 protected or special areas (parks, reserves, Lumbini).
- Parses the shapefile off the UI thread (`compute`), so the app stays responsive while it loads.
- Runs on Android, iOS and the web.

| By province | By type | Search result | Tap to identify |
|---|---|---|---|
| ![](screenshots/provinces.png) | ![](screenshots/types.png) | ![](screenshots/details.png) | ![](screenshots/tap.png) |

## Run it

```sh
git clone https://github.com/sharmadhiraj/nepal_local_level_gis_map.git
cd nepal_local_level_gis_map
flutter pub get
flutter run
```

Requires Flutter 3.47 or newer (Dart 3.13).

## How the shapefile is read

The [shapefile](https://pub.dev/packages/shapefile) package turns the `.shp` and `.dbf` streams into GeoJSON-style
maps, and `LocalLevel.parseFeatures` maps each feature to a model:

```dart
final collection = await featureCollection(Stream.value(shpBytes), dbf: Stream.value(dbfBytes));
final localLevels = LocalLevel.parseFeatures(
  (collection["features"] as List<dynamic>).cast<Map<String, dynamic>>(),
);
```

| `.dbf` field | Model field | Example |
|---|---|---|
| `GaPa_NaPa` | `name` | `Pokhara Lekhnath` |
| `Type_GN` | `type` (`LocalLevelType`) | `Mahanagarpalika` becomes Metropolitan City |
| `DISTRICT` | `district` | `NAWALPARASI_E` becomes Nawalparasi East |
| `STATE_CODE` | `province` (`Province`) | `4` becomes Gandaki |

Records that share a name and district (a local level drawn as two shapes) are grouped into one entry, so search and
selection highlight the whole area. To use your own shapefile, replace the two files in `assets/` and adjust the
field names in `lib/models/local_level.dart`.

## Project layout

```
lib/
  main.dart                    app and theme
  data/local_levels_loader.dart    reads the assets and parses them in the background
  models/                      LocalLevel, LocalLevelType, Province, MapColoring
  features/map/                map screen, search, details card and legend
test/                          parser tests on the bundled data, widget and small-screen tests
```

## Data and credits

- Boundaries: [Open Knowledge Nepal, Local Boundaries](https://github.com/openknowledgenp/localboundaries),
  CC BY 4.0. Names and types follow that dataset, so a few names may predate later renames (for example
  Pokhara Lekhnath is now Pokhara).
- Map tiles: © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). The public tile server suits
  light use like this sample; use your own tile provider for heavy traffic
  ([tile usage policy](https://operations.osmfoundation.org/policies/tiles/)).

## Migrating from 1.x

- The 17 MB unnamed `assets/local_unit.shp` is replaced by `assets/local_levels.shp` and `assets/local_levels.dbf`
  (2.8 MB together, with attributes).
- `lib/screens/home.dart` and `lib/util/constants.dart` are gone; the map lives in `lib/features/map/map_screen.dart`.
- Android uses Kotlin DSL Gradle files and iOS uses Swift Package Manager (no CocoaPods).

## License

Code: MIT, see [LICENSE](LICENSE). Boundary data: CC BY 4.0 (see above).
