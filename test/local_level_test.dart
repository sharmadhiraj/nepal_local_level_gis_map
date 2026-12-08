import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:nepal_local_level_gis_map/data/local_levels_loader.dart';
import 'package:nepal_local_level_gis_map/models/local_level.dart';
import 'package:nepal_local_level_gis_map/models/local_level_type.dart';
import 'package:nepal_local_level_gis_map/models/province.dart';

void main() {
  late List<LocalLevel> localLevels;

  setUpAll(() async {
    localLevels = await parseLocalLevels((
      shapes: File(localLevelsShapefile).readAsBytesSync(),
      table: File(localLevelsTable).readAsBytesSync(),
    ));
  });

  LocalLevel named(String name, String district) =>
      localLevels.singleWhere((level) => level.name == name && level.district == district);

  test("reads every record with its attributes from the .shp and .dbf", () {
    final int shapes = localLevels.fold(0, (total, level) => total + level.shapes.length);
    expect(shapes, 777);
    expect(
      localLevels
          .where((level) => level.type.category != LocalLevelCategory.protectedArea)
          .map((level) => "${level.name}|${level.district}"),
      hasLength(753),
    );
    expect(localLevels.map((level) => level.district).toSet(), hasLength(77));
    expect(localLevels.map((level) => level.province).toSet(), Province.values.toSet());
  });

  test("counts the local level types Nepal has", () {
    int count(LocalLevelType type) => localLevels.where((level) => level.type == type).length;
    expect(count(LocalLevelType.metropolitanCity), 6);
    expect(count(LocalLevelType.subMetropolitanCity), 11);
    expect(count(LocalLevelType.municipality), 276);
    expect(count(LocalLevelType.ruralMunicipality), 460);
  });

  test("maps a known local level to readable names", () {
    final LocalLevel kathmandu = named("Kathmandu", "Kathmandu");
    expect(kathmandu.type, LocalLevelType.metropolitanCity);
    expect(kathmandu.province, Province.bagmati);
    expect(kathmandu.summary, "Metropolitan City, Kathmandu, Bagmati");
    expect(kathmandu.bounds.contains(const LatLng(27.7172, 85.324)), isTrue);
  });

  test("groups a local level split into two records", () {
    expect(named("Bansagadhi", "Bardiya").shapes, hasLength(2));
  });

  test("keeps the hole of a polygon", () {
    expect(localLevels.any((level) => level.shapes.any((rings) => rings.length > 1)), isTrue);
  });

  test("finds the local level under a point, including small ones in the Kathmandu Valley", () {
    expect(LocalLevel.at(localLevels, const LatLng(27.7172, 85.324))?.name, "Kathmandu");
    expect(LocalLevel.at(localLevels, const LatLng(27.6727, 85.4298))?.name, "Bhaktapur");
    expect(LocalLevel.at(localLevels, const LatLng(28.2096, 83.9856))?.name, "Pokhara Lekhnath");
    expect(LocalLevel.at(localLevels, const LatLng(25.6, 85.1)), isNull);
  });

  test("formats district names", () {
    expect(LocalLevel.formatDistrict("NAWALPARASI_E"), "Nawalparasi East");
    expect(LocalLevel.formatDistrict("RUKUM_W"), "Rukum West");
    expect(LocalLevel.formatDistrict("KATHMANDU"), "Kathmandu");
  });

  test("matches search by name or district, ignoring case", () {
    final LocalLevel kathmandu = named("Kathmandu", "Kathmandu");
    expect(kathmandu.matches("kathm"), isTrue);
    expect(kathmandu.matches(" KATHMANDU "), isTrue);
    expect(kathmandu.matches("lalitpur"), isFalse);
  });
}
