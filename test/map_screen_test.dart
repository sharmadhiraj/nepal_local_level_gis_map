import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nepal_local_level_gis_map/features/map/map_screen.dart';
import 'package:nepal_local_level_gis_map/models/local_level.dart';

void main() {
  setUpAll(() {
    final String cacheDirectory = Directory.systemTemp.createTempSync("tiles").path;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel("plugins.flutter.io/path_provider"),
      (_) async => cacheDirectory,
    );
  });

  Future<void> pumpLoadedMap(WidgetTester tester, {double textScale = 1}) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const MapScreen(title: "Nepal Local Levels"),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 3)));
    await tester.pump();
  }

  testWidgets("shows the province legend with counts once the shapefile loads", (tester) async {
    await pumpLoadedMap(tester);
    expect(find.text("Bagmati (124)"), findsOneWidget);
    expect(find.byTooltip("Search local levels"), findsOneWidget);
    final PolygonLayer<LocalLevel> boundaries = tester.widget(find.byType(PolygonLayer<LocalLevel>));
    expect(boundaries.polygons, hasLength(777));
  });

  testWidgets("switches the legend to local level types", (tester) async {
    await pumpLoadedMap(tester);
    await tester.tap(find.text("By type"));
    await tester.pump();
    expect(find.text("Metropolitan City (6)"), findsOneWidget);
  });

  testWidgets("search selects a local level and shows its details", (tester) async {
    await pumpLoadedMap(tester);
    await tester.tap(find.byTooltip("Search local levels"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), "Kathmandu");
    await tester.pumpAndSettle();
    await tester.tap(find.text("Metropolitan City, Kathmandu, Bagmati"));
    await tester.pumpAndSettle();
    expect(find.text("Kathmandu"), findsWidgets);
    expect(find.byTooltip("Close details"), findsOneWidget);
  });

  testWidgets("fits a 320 dp wide phone with large text and a selection", (tester) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpLoadedMap(tester, textScale: 1.5);
    await tester.tap(find.text("By type"));
    await tester.tap(find.byTooltip("Search local levels"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), "Pokhara");
    await tester.pumpAndSettle();
    await tester.tap(find.text("Metropolitan City, Kaski, Gandaki"));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byTooltip("Close details"), findsOneWidget);
  });
}
