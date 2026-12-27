import 'package:material_ui/material_ui.dart';

/// Kıbrıs Genişletme Paketi alt şehirleri (4 sekme).
enum CyprusCity {
  girne,
  lefkosa,
  gazimagusa,
  iskele,
}

extension CyprusCityExtension on CyprusCity {
  String get label {
    switch (this) {
      case CyprusCity.girne:
        return 'Girne';
      case CyprusCity.lefkosa:
        return 'Lefkoşa';
      case CyprusCity.gazimagusa:
        return 'Gazimağusa';
      case CyprusCity.iskele:
        return 'İskele';
    }
  }

  String get fullLabel {
    switch (this) {
      case CyprusCity.girne:
        return 'Girne';
      case CyprusCity.lefkosa:
        return 'Lefkoşa';
      case CyprusCity.gazimagusa:
        return 'Gazimağusa';
      case CyprusCity.iskele:
        return 'İskele / Karpaz';
    }
  }

  Color get accentColor {
    switch (this) {
      case CyprusCity.girne:
        return const Color(0xFFD4AF37);
      case CyprusCity.lefkosa:
        return const Color(0xFF38BDF8);
      case CyprusCity.gazimagusa:
        return const Color(0xFFFB923C);
      case CyprusCity.iskele:
        return const Color(0xFF2DD4BF);
    }
  }

  IconData get icon {
    switch (this) {
      case CyprusCity.girne:
        return Icons.casino_rounded;
      case CyprusCity.lefkosa:
        return Icons.account_balance_rounded;
      case CyprusCity.gazimagusa:
        return Icons.directions_boat_filled_rounded;
      case CyprusCity.iskele:
        return Icons.sailing_rounded;
    }
  }
}

/// Kıbrıs Genişletme Paketi tek tesis modeli (maksimum seviye 3).
class CyprusFacilityModel {
  static const int maxLevel = 3;

  final String id;
  final CyprusCity city;
  final String name;
  final String description;
  final String bonusBadge;
  final String imagePath;
  final double buyPrice;
  final double baseWeeklyIncome;
  final double baseWeeklyUpkeep;
  final double radarImpactOnBuy;
  final double weeklyRadarDropPerLevel; // Örn. 0.025 => Sv.1'de -%2.5/hf
  final double weeklyRiskRadarGain; // Örn. 0.01 => riskli tesislerde +ısı
  final double networkGainOnBuy;
  final int prestigeBonusPerLevel;
  final bool isHighRisk;
  final IconData fallbackIcon;

  const CyprusFacilityModel({
    required this.id,
    required this.city,
    required this.name,
    required this.description,
    required this.bonusBadge,
    required this.imagePath,
    required this.buyPrice,
    required this.baseWeeklyIncome,
    required this.baseWeeklyUpkeep,
    this.radarImpactOnBuy = 0.0,
    this.weeklyRadarDropPerLevel = 0.0,
    this.weeklyRiskRadarGain = 0.0,
    this.networkGainOnBuy = 0.02,
    this.prestigeBonusPerLevel = 20,
    this.isHighRisk = false,
    required this.fallbackIcon,
  });

  /// Seviyeye göre gelir çarpanı (Sv.1: 1.0x, Sv.2: 1.55x, Sv.3: 2.25x).
  static double incomeMultiplier(int level) {
    switch (level) {
      case 2:
        return 1.55;
      case 3:
        return 2.25;
      default:
        return 1.0;
    }
  }

  double incomeAtLevel(int level) {
    if (level <= 0) return 0.0;
    return baseWeeklyIncome * incomeMultiplier(level.clamp(1, maxLevel));
  }

  double upkeepAtLevel(int level) {
    if (level <= 0) return 0.0;
    final factor = level == 1 ? 1.0 : (level == 2 ? 1.25 : 1.55);
    return baseWeeklyUpkeep * factor;
  }

  double upgradeCostFromLevel(int currentLevel) {
    if (currentLevel == 1) return (buyPrice * 0.65).roundToDouble();
    if (currentLevel == 2) return (buyPrice * 1.10).roundToDouble();
    return 0.0;
  }
}

/// 4 alt şehir x 2 tesis = 8 Kıbrıs tesisi kataloğu.
class CyprusExpansionCatalog {
  /// Kıbrıs genişletmesinin açılması için gereken minimum Gölge Ağı (%70).
  static const double requiredNetwork = 0.70;

  static const String hotelId = 'cyprus_girne_hotel';
  static const String casinoId = 'cyprus_girne_casino';
  static const String financeId = 'cyprus_lefkosa_finance';
  static const String jetId = 'cyprus_lefkosa_jet';
  static const String portId = 'cyprus_magusa_port';
  static const String smugglingId = 'cyprus_magusa_smuggling';
  static const String marinaId = 'cyprus_iskele_marina';
  static const String shelterId = 'cyprus_iskele_shelter';

  static const List<CyprusFacilityModel> allFacilities = [
    // Şehir 1: Girne
    CyprusFacilityModel(
      id: hotelId,
      city: CyprusCity.girne,
      name: 'Lüks Otel & Resort',
      description:
          'Akdeniz kıyısında 5 yıldızlı VIP resort. Düzenli yüksek pasif gelir ve güçlü itibar/nüfuz artışı sağlar.',
      bonusBadge: 'Yüksek Pasif Gelir • +35 Prestij/Sv',
      imagePath: 'assets/images/kibris_girne_otel.jpg',
      buyPrice: 48000.0,
      baseWeeklyIncome: 2900.0,
      baseWeeklyUpkeep: 550.0,
      radarImpactOnBuy: 0.02,
      networkGainOnBuy: 0.03,
      prestigeBonusPerLevel: 35,
      fallbackIcon: Icons.hotel_rounded,
    ),
    CyprusFacilityModel(
      id: casinoId,
      city: CyprusCity.girne,
      name: 'Büyük Kumarhane (Casino)',
      description:
          'Yüksek limitli masalardan çok yüksek haftalık nakit akışı; ancak denetim ve radar riski barındırır.',
      bonusBadge: 'Çok Yüksek Nakit • Yüksek Risk',
      imagePath: 'assets/images/kibris_girne_kumarhane.jpg',
      buyPrice: 65000.0,
      baseWeeklyIncome: 4600.0,
      baseWeeklyUpkeep: 780.0,
      radarImpactOnBuy: 0.05,
      weeklyRiskRadarGain: 0.012,
      networkGainOnBuy: 0.04,
      prestigeBonusPerLevel: 28,
      isHighRisk: true,
      fallbackIcon: Icons.casino_rounded,
    ),

    // Şehir 2: Lefkoşa
    CyprusFacilityModel(
      id: financeId,
      city: CyprusCity.lefkosa,
      name: 'Offshore / Finans Ofisi',
      description:
          'Vergi ve inceleme krizlerinin etkisini azaltır, uluslararası hesaplarda nakdi güvenli tutar.',
      bonusBadge: 'Radar Artışı -%12/Sv • Güvenli Kasa',
      imagePath: 'assets/images/kibris_lefkosa_finans.jpg',
      buyPrice: 52000.0,
      baseWeeklyIncome: 2100.0,
      baseWeeklyUpkeep: 420.0,
      radarImpactOnBuy: -0.02,
      weeklyRadarDropPerLevel: 0.008,
      networkGainOnBuy: 0.03,
      prestigeBonusPerLevel: 24,
      fallbackIcon: Icons.account_balance_rounded,
    ),
    CyprusFacilityModel(
      id: jetId,
      city: CyprusCity.lefkosa,
      name: 'Özel Jet & Helikopter Terminali',
      description:
          'Hızlı kaçış, VIP müşteri transferi ve Girne Otel/Kumarhane cirosuna +%15 bonus sağlar.',
      bonusBadge: 'Girne Cirosu +%15 • VIP Transfer',
      imagePath: 'assets/images/kibris_lefkosa_jet_terminal.jpg',
      buyPrice: 74000.0,
      baseWeeklyIncome: 2400.0,
      baseWeeklyUpkeep: 680.0,
      radarImpactOnBuy: 0.01,
      weeklyRadarDropPerLevel: 0.006,
      networkGainOnBuy: 0.04,
      prestigeBonusPerLevel: 40,
      fallbackIcon: Icons.flight_takeoff_rounded,
    ),

    // Şehir 3: Gazimağusa
    CyprusFacilityModel(
      id: portId,
      city: CyprusCity.gazimagusa,
      name: 'Özel Liman & Serbest Bölge Deposu',
      description:
          'Yasal dış ticaret geliri ve anakara lojistik/fabrika mülkleriyle +%8 sinerji bonusu verir.',
      bonusBadge: 'Anakara Sinerjisi +%8 • Yasal Ticaret',
      imagePath: 'assets/images/kibris_magusa_liman.jpg',
      buyPrice: 58000.0,
      baseWeeklyIncome: 3100.0,
      baseWeeklyUpkeep: 590.0,
      radarImpactOnBuy: 0.02,
      networkGainOnBuy: 0.035,
      prestigeBonusPerLevel: 26,
      fallbackIcon: Icons.warehouse_rounded,
    ),
    CyprusFacilityModel(
      id: smugglingId,
      city: CyprusCity.gazimagusa,
      name: 'Karanlık İskele (Kaçakçılık Ağı)',
      description:
          'Yüksek kârlı riskli "gölge sevkiyat" geliri; yakalanma/baskın durumunda ceza ve ısı artışı riski taşır.',
      bonusBadge: 'Gölge Sevkiyat • Yüksek Risk/Kâr',
      imagePath: 'assets/images/kibris_magusa_kacakcilik.jpg',
      buyPrice: 44000.0,
      baseWeeklyIncome: 3900.0,
      baseWeeklyUpkeep: 480.0,
      radarImpactOnBuy: 0.06,
      weeklyRiskRadarGain: 0.015,
      networkGainOnBuy: 0.04,
      prestigeBonusPerLevel: 12,
      isHighRisk: true,
      fallbackIcon: Icons.nightlight_round,
    ),

    // Şehir 4: İskele / Karpaz
    CyprusFacilityModel(
      id: marinaId,
      city: CyprusCity.iskele,
      name: 'Özel Yat Limanı (Marina)',
      description:
          'Düzenli bağlama/kira geliri ve deniz üzerinden düşük riskli sevkiyat avantajı sağlar.',
      bonusBadge: 'Düşük Riskli Sevkiyat • Marina Geliri',
      imagePath: 'assets/images/kibris_iskele_marina.jpg',
      buyPrice: 54000.0,
      baseWeeklyIncome: 2800.0,
      baseWeeklyUpkeep: 490.0,
      radarImpactOnBuy: 0.01,
      weeklyRadarDropPerLevel: 0.005,
      networkGainOnBuy: 0.03,
      prestigeBonusPerLevel: 32,
      fallbackIcon: Icons.sailing_rounded,
    ),
    CyprusFacilityModel(
      id: shelterId,
      city: CyprusCity.iskele,
      name: 'Helikopter Pistli Gizli Villa / Sığınak',
      description:
          'Aranma/ısı seviyesini hızla düşürür, kriz anlarında güvenli sığınak görevi görür.',
      bonusBadge: 'Haftalık Radar -%2.5/Sv • Güvenli Sığınak',
      imagePath: 'assets/images/kibris_iskele_siginak.jpg',
      buyPrice: 62000.0,
      baseWeeklyIncome: 800.0,
      baseWeeklyUpkeep: 420.0,
      radarImpactOnBuy: -0.05,
      weeklyRadarDropPerLevel: 0.025,
      networkGainOnBuy: 0.025,
      prestigeBonusPerLevel: 38,
      fallbackIcon: Icons.villa_rounded,
    ),
  ];

  static List<CyprusFacilityModel> facilitiesForCity(CyprusCity city) {
    return allFacilities.where((f) => f.city == city).toList();
  }

  static CyprusFacilityModel? findById(String id) {
    for (final f in allFacilities) {
      if (f.id == id) return f;
    }
    return null;
  }

  /// Toplam haftalık Kıbrıs brüt gelirini hesaplar (Jet Terminali -> Girne bonusu dahil).
  static double calculateTotalWeeklyIncome(Map<String, int> levels) {
    final hasJetTerminal = (levels[jetId] ?? 0) > 0;
    double total = 0.0;
    for (final f in allFacilities) {
      final lvl = levels[f.id] ?? 0;
      if (lvl <= 0) continue;
      double inc = f.incomeAtLevel(lvl);
      if (hasJetTerminal && (f.id == hotelId || f.id == casinoId)) {
        inc *= 1.15;
      }
      total += inc;
    }
    return total;
  }

  /// Toplam haftalık Kıbrıs bakım gideri.
  static double calculateTotalWeeklyUpkeep(Map<String, int> levels) {
    double total = 0.0;
    for (final f in allFacilities) {
      final lvl = levels[f.id] ?? 0;
      if (lvl <= 0) continue;
      total += f.upkeepAtLevel(lvl);
    }
    return total;
  }

  /// Offshore Finans Ofisi'nin radar artış azaltma çarpanı (maks -%30).
  static double offshoreRadarMultiplier(Map<String, int> levels) {
    final financeLvl = (levels[financeId] ?? 0).clamp(0, 3);
    return (1.0 - (financeLvl * 0.10)).clamp(0.70, 1.0);
  }

  /// Gazimağusa Özel Liman'ın anakara mülk gelirlerine sinerji çarpanı (+%8 / tesis).
  static double mainlandPortSynergyMultiplier(Map<String, int> levels) {
    final portLvl = (levels[portId] ?? 0).clamp(0, 3);
    if (portLvl <= 0) return 1.0;
    return 1.0 + (portLvl * 0.04); // Sv.1: +%4, Sv.2: +%8, Sv.3: +%12
  }

  /// Kıbrıs tesislerinin haftalık net Radar etkisi (negatif = soğutma).
  static double calculateWeeklyRadarDelta(Map<String, int> levels) {
    double delta = 0.0;
    for (final f in allFacilities) {
      final lvl = (levels[f.id] ?? 0).clamp(0, 3);
      if (lvl <= 0) continue;
      delta -= f.weeklyRadarDropPerLevel * lvl;
      delta += f.weeklyRiskRadarGain * (1.0 + (lvl - 1) * 0.2);
    }
    return delta.clamp(-0.08, 0.05);
  }

  /// Kıbrıs tesislerinin toplam prestij katkısı.
  static int calculateTotalPrestige(Map<String, int> levels) {
    int total = 0;
    for (final f in allFacilities) {
      final lvl = (levels[f.id] ?? 0).clamp(0, 3);
      if (lvl <= 0) continue;
      total += f.prestigeBonusPerLevel * lvl;
    }
    return total;
  }
}
