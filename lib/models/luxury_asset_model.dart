import 'package:material_ui/material_ui.dart';
import '../services/localization_service.dart';

/// Lüks yaşam varlıklarının 4 ana kategorisi.
enum LuxuryCategory {
  car,
  house,
  yacht,
  jewelry,
}

extension LuxuryCategoryExtension on LuxuryCategory {
  String get labelTr {
    switch (this) {
      case LuxuryCategory.car:
        return 'Araba';
      case LuxuryCategory.house:
        return 'Ev';
      case LuxuryCategory.yacht:
        return 'Yat';
      case LuxuryCategory.jewelry:
        return 'Mücevher';
    }
  }

  String get shortLabelTr => labelTr;

  IconData get icon {
    switch (this) {
      case LuxuryCategory.car:
        return Icons.directions_car_filled_rounded;
      case LuxuryCategory.house:
        return Icons.villa_rounded;
      case LuxuryCategory.yacht:
        return Icons.sailing_rounded;
      case LuxuryCategory.jewelry:
        return Icons.diamond_rounded;
    }
  }

  Color get color {
    switch (this) {
      case LuxuryCategory.car:
        return const Color(0xFFFF4D4F);
      case LuxuryCategory.house:
        return const Color(0xFF38BDF8);
      case LuxuryCategory.yacht:
        return const Color(0xFF2DD4BF);
      case LuxuryCategory.jewelry:
        return const Color(0xFFD4AF37);
    }
  }
}

/// Oyuncunun satın alıp satabileceği, görselli, prestij ve radar etkisi olan lüks varlık.
class LuxuryAssetModel {
  final String id;
  final String name;
  final String description;
  final String category; // "Araba", "Ev", "Yat", "Mücevher"
  final LuxuryCategory categoryType;
  final double purchasePrice;
  final double sellPrice;
  final double upkeepCost;
  final int prestigeBonus;
  final double radarImpact;
  final String imagePath;
  final bool allowMultiple; // Mücevherler hediye edilebilmesi için birden fazla alınabilir
  final int affectionBonus; // Hediye edildiğinde sağladığı İlgi artışı (%)
  int ownedCount;

  LuxuryAssetModel({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryType,
    required this.purchasePrice,
    required this.sellPrice,
    required this.upkeepCost,
    required this.prestigeBonus,
    required this.radarImpact,
    required this.imagePath,
    this.allowMultiple = false,
    this.affectionBonus = 32,
    this.ownedCount = 0,
  }) : category = categoryType.labelTr;

  // Geriye dönük uyumluluk getter'ları
  String get subtitle => description;
  double get buyPrice => purchasePrice;
  double get weeklyUpkeep => upkeepCost;
  int get prestigePoints => prestigeBonus;

  bool get isOwned => ownedCount > 0;

  bool get canBuyMore => allowMultiple || ownedCount == 0;

  int get totalPrestige => ownedCount * prestigeBonus;

  double get totalWeeklyUpkeep => ownedCount * upkeepCost;
}

/// Başlangıç lüks varlık kataloğu ve 5 kademeli Prestij statü hesaplamaları.
class LuxuryAssetCatalog {
  static List<LuxuryAssetModel> createInitialAssets() {
    return [
      LuxuryAssetModel(
        id: 'luxury_sedan',
        name: 'Siyah Zırhlı Sedan',
        description: 'VIP koruma camlı makam aracı • Şehirde sessiz güç simgesi',
        categoryType: LuxuryCategory.car,
        purchasePrice: 2450.0,
        sellPrice: 1850.0,
        upkeepCost: 45.0,
        prestigeBonus: 20,
        radarImpact: 0.02,
        imagePath: 'assets/images/luxury_sedan.jpg',
      ),
      LuxuryAssetModel(
        id: 'luxury_sport',
        name: 'İtalyan Süper Spor',
        description: 'Boğaz hattında tüm bakışları üzerine çeken V12 koleksiyon',
        categoryType: LuxuryCategory.car,
        purchasePrice: 14500.0,
        sellPrice: 11200.0,
        upkeepCost: 120.0,
        prestigeBonus: 50,
        radarImpact: 0.04,
        imagePath: 'assets/images/luxury_sport.jpg',
      ),
      LuxuryAssetModel(
        id: 'luxury_mansion',
        name: 'Bosphorus Yalı',
        description: 'Özel iskeleli tarihi Boğaz yalısı • Kapalı davetlerin adresi',
        categoryType: LuxuryCategory.house,
        purchasePrice: 85000.0,
        sellPrice: 68000.0,
        upkeepCost: 450.0,
        prestigeBonus: 180,
        radarImpact: 0.08,
        imagePath: 'assets/images/luxury_mansion.jpg',
      ),
      LuxuryAssetModel(
        id: 'luxury_yacht',
        name: 'Süper Motoryat',
        description: 'Ege ve Boğaz sularında VIP partiler ve özel kaçamaklar',
        categoryType: LuxuryCategory.yacht,
        purchasePrice: 125000.0,
        sellPrice: 98000.0,
        upkeepCost: 750.0,
        prestigeBonus: 260,
        radarImpact: 0.05,
        imagePath: 'assets/images/luxury_yacht.jpg',
      ),
      LuxuryAssetModel(
        id: 'jewelry_gold_necklace',
        name: 'Altın Zincir Kolye',
        description: 'Şık ve zarif hediye • İlişkilerde İlgi +%15 sağlar',
        categoryType: LuxuryCategory.jewelry,
        purchasePrice: 3500.0,
        sellPrice: 2800.0,
        upkeepCost: 0.0,
        prestigeBonus: 8,
        radarImpact: 0.005,
        imagePath: 'assets/images/mucevher_altin_kolye.jpg',
        allowMultiple: true,
        affectionBonus: 15,
      ),
      LuxuryAssetModel(
        id: 'jewelry_diamond_ring',
        name: 'Pırlanta Tektaş Yüzük',
        description: 'Göz alıcı klasik hediye • İlişkilerde İlgi +%25 sağlar',
        categoryType: LuxuryCategory.jewelry,
        purchasePrice: 8500.0,
        sellPrice: 6800.0,
        upkeepCost: 0.0,
        prestigeBonus: 18,
        radarImpact: 0.008,
        imagePath: 'assets/images/mucevher_pirlanta_yuzuk.jpg',
        allowMultiple: true,
        affectionBonus: 25,
      ),
      LuxuryAssetModel(
        id: 'jewelry_emerald_bracelet',
        name: 'Zümrüt Taşlı Bileklik',
        description: 'Nadir işçilikli bileklik • İlişkilerde İlgi +%35 sağlar',
        categoryType: LuxuryCategory.jewelry,
        purchasePrice: 14000.0,
        sellPrice: 11200.0,
        upkeepCost: 0.0,
        prestigeBonus: 30,
        radarImpact: 0.01,
        imagePath: 'assets/images/mucevher_zumrut_bileklik.jpg',
        allowMultiple: true,
        affectionBonus: 35,
      ),
      LuxuryAssetModel(
        id: 'jewelry_swiss_watch',
        name: 'İsviçre Lüks Kol Saati',
        description: 'Özel seri koleksiyon saati • İlişkilerde İlgi +%50 sağlar',
        categoryType: LuxuryCategory.jewelry,
        purchasePrice: 28000.0,
        sellPrice: 22400.0,
        upkeepCost: 0.0,
        prestigeBonus: 55,
        radarImpact: 0.015,
        imagePath: 'assets/images/mucevher_isvicre_saat.jpg',
        allowMultiple: true,
        affectionBonus: 50,
      ),
      LuxuryAssetModel(
        id: 'luxury_jewelry',
        name: 'Elmas & Zümrüt Set',
        description: 'Bakımsız prestij yatırımı • İlişkilerde İlgi +%32 sağlar',
        categoryType: LuxuryCategory.jewelry,
        purchasePrice: 18000.0,
        sellPrice: 14400.0,
        upkeepCost: 0.0,
        prestigeBonus: 40,
        radarImpact: 0.01,
        imagePath: 'assets/images/luxury_jewelry.jpg',
        allowMultiple: true,
        affectionBonus: 32,
      ),
    ];
  }

  /// Toplam Prestij puanına göre cemiyet statüsü unvanını döner.
  static String statusTitleForPrestige(int prestige) {
    return statusInfoForPrestige(prestige).title;
  }

  /// 5 kademeli prestij unvanı:
  /// <30 Gözden Uzak, 30-79 Cemiyetin Yeni Yüzü, 80-149 Cemiyet Favorisi,
  /// 150-299 Yeraltı Aristokratı, 300+ Şehrin Sahibi.
  static PrestigeStatusInfo statusInfoForPrestige(int prestige) {
    final loc = LocalizationService.instance;
    if (prestige >= 300) {
      return PrestigeStatusInfo(
        title: loc.t('prestige_4_title'),
        subtitle: loc.t('prestige_4_sub'),
        minPrestige: 300,
        nextThreshold: null,
        color: const Color(0xFFD4AF37),
        icon: Icons.workspace_premium_rounded,
      );
    }
    if (prestige >= 150) {
      return PrestigeStatusInfo(
        title: loc.t('prestige_3_title'),
        subtitle: loc.t('prestige_3_sub'),
        minPrestige: 150,
        nextThreshold: 300,
        color: const Color(0xFFC084FC),
        icon: Icons.diamond_rounded,
      );
    }
    if (prestige >= 80) {
      return PrestigeStatusInfo(
        title: loc.t('prestige_2_title'),
        subtitle: loc.t('prestige_2_sub'),
        minPrestige: 80,
        nextThreshold: 150,
        color: const Color(0xFFF472B6),
        icon: Icons.camera_alt_rounded,
      );
    }
    if (prestige >= 30) {
      return PrestigeStatusInfo(
        title: loc.t('prestige_1_title'),
        subtitle: loc.t('prestige_1_sub'),
        minPrestige: 30,
        nextThreshold: 80,
        color: const Color(0xFF38BDF8),
        icon: Icons.auto_awesome_rounded,
      );
    }
    return PrestigeStatusInfo(
      title: loc.t('prestige_0_title'),
      subtitle: loc.t('prestige_0_sub'),
      minPrestige: 0,
      nextThreshold: 30,
      color: Colors.white70,
      icon: Icons.visibility_off_outlined,
    );
  }
}

/// Oyuncunun prestij puanına bağlı cemiyet statüsü görsel bilgisi.
class PrestigeStatusInfo {
  final String title;
  final String subtitle;
  final int minPrestige;
  final int? nextThreshold;
  final Color color;
  final IconData icon;

  const PrestigeStatusInfo({
    required this.title,
    required this.subtitle,
    required this.minPrestige,
    required this.nextThreshold,
    required this.color,
    required this.icon,
  });

  double progressFor(int prestige) {
    final next = nextThreshold;
    if (next == null) return 1.0;
    final span = (next - minPrestige).clamp(1, 99999);
    return ((prestige - minPrestige) / span).clamp(0.0, 1.0);
  }
}
