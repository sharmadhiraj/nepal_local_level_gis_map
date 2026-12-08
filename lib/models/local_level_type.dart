import 'package:flutter/material.dart';

enum LocalLevelCategory {
  metropolitanCity("Metropolitan City", Color(0xFFD81B60)),
  subMetropolitanCity("Sub-Metropolitan City", Color(0xFFF4511E)),
  municipality("Municipality", Color(0xFF1E88E5)),
  ruralMunicipality("Rural Municipality", Color(0xFF43A047)),
  protectedArea("Protected or Special Area", Color(0xFF757575));

  const LocalLevelCategory(this.label, this.color);

  final String label;
  final Color color;
}

enum LocalLevelType {
  metropolitanCity("Metropolitan City", "Mahanagarpalika", LocalLevelCategory.metropolitanCity),
  subMetropolitanCity("Sub-Metropolitan City", "Upamahanagarpalika", LocalLevelCategory.subMetropolitanCity),
  municipality("Municipality", "Nagarpalika", LocalLevelCategory.municipality),
  ruralMunicipality("Rural Municipality", "Gaunpalika", LocalLevelCategory.ruralMunicipality),
  nationalPark("National Park", "National Park", LocalLevelCategory.protectedArea),
  wildlifeReserve("Wildlife Reserve", "Wildlife Reserve", LocalLevelCategory.protectedArea),
  huntingReserve("Hunting Reserve", "Hunting Reserve", LocalLevelCategory.protectedArea),
  watershedReserve(
    "Watershed and Wildlife Reserve",
    "Watershed and Wildlife Reserve",
    LocalLevelCategory.protectedArea,
  ),
  developmentArea("Development Area", "Development Area", LocalLevelCategory.protectedArea);

  const LocalLevelType(this.label, this.sourceName, this.category);

  final String label;
  final String sourceName;
  final LocalLevelCategory category;

  bool get isLocalLevel => category != LocalLevelCategory.protectedArea;

  static LocalLevelType fromSourceName(String sourceName) => values.firstWhere((type) => type.sourceName == sourceName);
}
