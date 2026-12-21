class PropertyModel {
  final String id;
  final String title;
  final String subtitle;
  final String imagePath; // Örn: 'assets/images/firin.png'
  final String iconKey;   // Görsel henüz yoksa gösterilecek simge anahtarı
  final double price;
  final double radarImpact;
  final double networkGain;
  final double inflationImpact;
  bool isOwned;

  PropertyModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.imagePath = '',
    this.iconKey = 'business',
    required this.price,
    required this.radarImpact,
    required this.networkGain,
    this.inflationImpact = 0.01,
    this.isOwned = false,
  });
}

class RegionModel {
  final String id;
  final String stageLabel; // Örn: "1. BÖLGE: MARMARA (İSTANBUL)"
  final String name;
  final String mapImagePath; // Bölge/harita önizleme görseli
  final double mapX; // Türkiye haritası üzerindeki X konumu (0.0 - 1.0)
  final double mapY; // Türkiye haritası üzerindeki Y konumu (0.0 - 1.0)
  final double requiredNetwork; // Kilidin açılması için gereken Gölge Ağı (0.0 - 1.0)
  final List<PropertyModel> properties;

  RegionModel({
    required this.id,
    required this.stageLabel,
    required this.name,
    this.mapImagePath = '',
    this.mapX = 0.5,
    this.mapY = 0.5,
    required this.requiredNetwork,
    required this.properties,
  });

  bool get isConquered => properties.isNotEmpty && properties.every((p) => p.isOwned);

  /// Bölgedeki mülklerin ele geçirilme yüzdesi (0.0 - 1.0)
  double get controlProgress {
    if (properties.isEmpty) return 0.0;
    final ownedCount = properties.where((p) => p.isOwned).length;
    return ownedCount / properties.length;
  }
}