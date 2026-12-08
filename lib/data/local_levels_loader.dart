import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nepal_local_level_gis_map/models/local_level.dart';
import 'package:shapefile/shapefile.dart';

const localLevelsShapefile = "assets/local_levels.shp";
const localLevelsTable = "assets/local_levels.dbf";

/// Loads the bundled shapefile (.shp geometry plus .dbf attributes) off the UI thread where the platform allows it.
Future<List<LocalLevel>> loadLocalLevels(AssetBundle bundle) async {
  final ByteData shapes = await bundle.load(localLevelsShapefile);
  final ByteData table = await bundle.load(localLevelsTable);
  return compute(parseLocalLevels, (shapes: _bytesOf(shapes), table: _bytesOf(table)));
}

Future<List<LocalLevel>> parseLocalLevels(({Uint8List shapes, Uint8List table}) files) async {
  final Map<String, dynamic> collection = await featureCollection(
    Stream.value(files.shapes),
    dbf: Stream.value(files.table),
  );
  final List<Map<String, dynamic>> features = (collection["features"] as List<dynamic>).cast<Map<String, dynamic>>();
  return LocalLevel.parseFeatures(features);
}

Uint8List _bytesOf(ByteData data) => data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
