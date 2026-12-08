import 'package:material_ui/material_ui.dart';
import 'package:nepal_local_level_gis_map/features/map/map_screen.dart';

const appName = "Nepal Local Levels";

void main() {
  runApp(const NepalLocalLevelsApp());
}

class NepalLocalLevelsApp extends StatelessWidget {
  const NepalLocalLevelsApp({super.key});

  static const _seedColor = Color(0xFF00796B);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: _seedColor),
      darkTheme: ThemeData(colorSchemeSeed: _seedColor, brightness: Brightness.dark),
      home: const MapScreen(title: appName),
    );
  }
}
