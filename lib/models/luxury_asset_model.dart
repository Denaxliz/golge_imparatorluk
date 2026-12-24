import 'package:material_ui/material_ui.dart';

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
        id: 'luxury_jewelry',
        name: 'Elmas & Zümrüt Set',
        description: 'Bakımsız prestij yatırımı • İlişkilerde lüks hediye olarak verilebilir',
        categoryType: LuxuryCategory.jewelry,
        purchasePrice: 18000.0,
        sellPrice: 14400.0,
        upkeepCost: 0.0,
        prestigeBonus: 40,
        radarImpact: 0.01,
        imagePath: 'assets/images/luxury_jewelry.jpg',
        allowMultiple: true,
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
    if (prestige >= 300) {
      return const PrestigeStatusInfo(
        title: 'Şehrin Sahibi',
        subtitle: 'Cemiyetin ve gecelerin tartışmasız zirvesindesin.',
        minPrestige: 300,
        nextThreshold: null,
        color: Color(0xFFD4AF37),
        icon: Icons.workspace_premium_rounded,
      );
    }
    if (prestige >= 150) {
      return const PrestigeStatusInfo(
        title: 'Yeraltı Aristokratı',
        subtitle: 'Hem gölgede hem sosyetede sözü kanun sayılan bir isimsin.',
        minPrestige: 150,
        nextThreshold: 300,
        color: Color(0xFFC084FC),
        icon: Icons.diamond_rounded,
      );
    }
    if (prestige >= 80) {
      return const PrestigeStatusInfo(
        title: 'Cemiyet Favorisi',
        subtitle: 'En seçkin davetlerin başköşesinde senin adın yazıyor.',
        minPrestige: 80,
        nextThreshold: 150,
        color: Color(0xFFF472B6),
        icon: Icons.camera_alt_rounded,
      );
    }
    if (prestige >= 30) {
      return const PrestigeStatusInfo(
        title: 'Cemiyetin Yeni Yüzü',
        subtitle: 'Seçkin kulislerde adın merakla fısıldanmaya başladı.',
        minPrestige: 30,
        nextThreshold: 80,
        color: Color(0xFF38BDF8),
        icon: Icons.auto_awesome_rounded,
      );
    }
    return const PrestigeStatusInfo(
      title: 'Gözden Uzak',
      subtitle: 'Henüz magazin kameralarından ve sosyeteden uzaktasın.',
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
