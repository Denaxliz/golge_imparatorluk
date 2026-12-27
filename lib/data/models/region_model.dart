class PropertyModel {
  static const int maxLevel = 3;
  static const double silentModeRadarReduction = 0.03; // Haftalık -%3 Radar

  final String id;
  final String title;
  final String subtitle;
  final String city; // İl sekmesi (eski kayıtlarda null ise varsayılan eşleşir)
  final String district; // İlçe / hazne başlığı
  final String imagePath; // Örn: 'assets/images/firin.png'
  final String iconKey; // Görsel henüz yoksa gösterilecek simge anahtarı
  final double price;
  final double radarImpact;
  final double networkGain;
  final double inflationImpact;
  bool isOwned;
  int level;
  bool isSilent;

  PropertyModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.city = 'Merkez',
    this.district = 'Merkez',
    this.imagePath = '',
    this.iconKey = 'business',
    required this.price,
    required this.radarImpact,
    required this.networkGain,
    this.inflationImpact = 0.01,
    this.isOwned = false,
    int level = 1,
    this.isSilent = false,
  }) : level = level.clamp(1, maxLevel);

  /// Mülk satın alınmışsa ve maksimum seviyede değilse yükseltilebilir.
  bool get canUpgrade => isOwned && level < maxLevel;

  /// Mülk son seviyeye (Sv.3) ulaştıysa true döner.
  bool get isMaxLevel => level >= maxLevel;

  /// Seviyeye göre gelir çarpanı (Sv.1: 1.0x, Sv.2: 1.6x, Sv.3: 2.35x).
  static double incomeMultiplierForLevel(int lvl) {
    switch (lvl) {
      case 2:
        return 1.60;
      case 3:
        return 2.35;
      default:
        return 1.0;
    }
  }

  /// Mevcut seviyedeki haftalık pasif gelir (aktifken).
  double get weeklyIncome => price * 0.045 * incomeMultiplierForLevel(level);

  /// Paravan (sessiz) modda gelir %0 olur; aktifken tam haftalık gelir döner.
  double get effectiveWeeklyIncome => (isOwned && !isSilent) ? weeklyIncome : 0.0;

  /// Paravan modundaki mülkün her hafta Devlet Radarını düşürme miktarı.
  double get weeklySilentRadarReduction =>
      (isOwned && isSilent) ? silentModeRadarReduction : 0.0;

  /// Bir sonraki seviyedeki haftalık pasif gelir.
  double get nextLevelWeeklyIncome =>
      isMaxLevel ? weeklyIncome : price * 0.045 * incomeMultiplierForLevel(level + 1);

  /// Yükseltme ile eklenecek ek haftalık gelir.
  double get upgradeIncomeGain => nextLevelWeeklyIncome - weeklyIncome;

  /// Mevcut seviyedeki haftalık bakım gideri.
  double get weeklyUpkeep {
    final factor = level == 1 ? 1.0 : (level == 2 ? 1.30 : 1.65);
    final cap = level == 1 ? 400.0 : (level == 2 ? 520.0 : 660.0);
    return (price * 0.015 * factor).clamp(0.10, cap);
  }

  /// Bir sonraki seviyeye yükseltme bedeli (Sv.1->2: %65, Sv.2->3: %115).
  double get upgradeCost {
    if (level == 1) return price * 0.65;
    if (level == 2) return price * 1.15;
    return 0.0;
  }

  /// Bir sonraki seviyeye yükseltildiğinde Gölge Ağı'na eklenecek ek katkı.
  double get upgradeNetworkGain {
    if (level == 1) return networkGain * 0.45;
    if (level == 2) return networkGain * 0.65;
    return 0.0;
  }

  /// Mülkün mevcut seviyesine göre toplam Gölge Ağı katkısı.
  double get totalNetworkContribution {
    if (level == 2) return networkGain * 1.45;
    if (level >= 3) return networkGain * 2.10;
    return networkGain;
  }

  /// Yükseltmenin Devlet Radarı'na ek etkisi.
  double get upgradeRadarImpact =>
      radarImpact >= 0 ? radarImpact * 0.35 : radarImpact * 0.45;

  /// Yükseltmenin piyasa enflasyonuna ek etkisi.
  double get upgradeInflationImpact => inflationImpact * 0.5;
}

class RegionModel {
  static const double defaultMunicipalityRelation = 0.15;

  final String id;
  final String stageLabel; // Örn: "1. BÖLGE: MARMARA (İSTANBUL)"
  final String name;
  final String mapImagePath; // Bölge/harita önizleme görseli
  final double mapX; // Türkiye haritası üzerindeki X konumu (0.0 - 1.0)
  final double mapY; // Türkiye haritası üzerindeki Y konumu (0.0 - 1.0)
  final double requiredNetwork; // Kilidin açılması için gereken Gölge Ağı (0.0 - 1.0)
  final List<PropertyModel> properties;
  double municipalityRelation; // Belediye İlişkisi (0.0 - 1.0)

  RegionModel({
    required this.id,
    required this.stageLabel,
    required this.name,
    this.mapImagePath = '',
    this.mapX = 0.5,
    this.mapY = 0.5,
    required this.requiredNetwork,
    required this.properties,
    double municipalityRelation = defaultMunicipalityRelation,
  }) : municipalityRelation = municipalityRelation.clamp(0.0, 1.0);

  int get municipalityPercent => (municipalityRelation * 100).round();

  bool get hasZoningAdvantage => municipalityRelation >= 0.50;

  bool get hasAuditShield => municipalityRelation >= 0.75;

  /// %50+ Belediye İlişkisi +%15, %75+ ise +%20 İmar & Ruhsat mülk geliri avantajı verir.
  double get municipalityIncomeMultiplier {
    if (municipalityRelation >= 0.75) return 1.20;
    if (municipalityRelation >= 0.50) return 1.15;
    return 1.0;
  }

  bool get isConquered => properties.isNotEmpty && properties.every((p) => p.isOwned);

  /// Bölgedeki mülklerin ele geçirilme yüzdesi (0.0 - 1.0)
  double get controlProgress {
    if (properties.isEmpty) return 0.0;
    final ownedCount = properties.where((p) => p.isOwned).length;
    return ownedCount / properties.length;
  }
}