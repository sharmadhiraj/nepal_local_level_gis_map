import 'package:flutter/material.dart';
import 'package:nepal_local_level_gis_map/screens/home.dart';
import 'package:nepal_local_level_gis_map/util/constants.dart';

void main() {
  runApp(const NepalLocalLevelGisMapApp());
}

class NepalLocalLevelGisMapApp extends StatelessWidget {
  const NepalLocalLevelGisMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: Constant.appName,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: false,
      ),
      home: const HomeScreen(),
    );
  }
}
