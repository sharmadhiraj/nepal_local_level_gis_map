import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:nepal_local_level_gis_map/util/constants.dart';
import 'package:shapefile/shapefile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<List<LatLng>> _polygons = [];

  @override
  void initState() {
    super.initState();
    _extractPolygonFromShapeFile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(title: const Text(Constant.appName));
  }

  Widget _buildBody() {
    return FlutterMap(
      options: const MapOptions(
        initialCenter: LatLng(28.26, 83.96),
        initialZoom: 7,
      ),
      children: [
        TileLayer(
          urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
        ),
        _buildPolygonLayer(),
      ],
    );
  }

  PolygonLayer _buildPolygonLayer() {
    return PolygonLayer(
      polygonCulling: false,
      polygons: _polygons
          .map(
            (e) => Polygon(
              points: e,
              borderStrokeWidth: 2,
              borderColor: Colors.blue,
            ),
          )
          .toList(),
    );
  }

  Future<List<int>> _loadAssetAsBytes() async {
    final ByteData byteData = await rootBundle.load("assets/local_unit.shp");
    return byteData.buffer.asUint8List();
  }

  Future<void> _extractPolygonFromShapeFile() async {
    List<Map<String, dynamic>> features = (await featureCollection(
        Stream.fromFuture(_loadAssetAsBytes())))["features"];
    setState(
      () {
        _polygons = features
            .map(
              (feature) => List<LatLng>.from(
                feature['geometry']['coordinates'][0].map(
                  (point) => LatLng(point[1], point[0]),
                ),
              ),
            )
            .toList();
      },
    );
  }
}
