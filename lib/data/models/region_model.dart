class PropertyModel {
  final String id;
  final String title;
  final String subtitle;
  final double price;
  final double radarImpact;
  final double networkGain;
  final double inflationImpact;
  bool isOwned;

  PropertyModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.radarImpact,
    required this.networkGain,
    this.inflationImpact = 0.01,
    this.isOwned = false,
  });
}

class RegionModel {
  final String id;
  final String stageLabel; // "1. AŞAMA: MAHALLE / İLÇE"
  final String name;
  final double requiredNetwork; // Kilidin açılması için gereken Gölge Ağı (0.0 - 1.0)
  final List<PropertyModel> properties;

  RegionModel({
    required this.id,
    required this.stageLabel,
    required this.name,
    required this.requiredNetwork,
    required this.properties,
  });

  bool get isConquered => properties.every((p) => p.isOwned);
}