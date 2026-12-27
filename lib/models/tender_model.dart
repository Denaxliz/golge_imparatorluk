import 'package:material_ui/material_ui.dart';

/// Büyük Kamu İhalelerine giriş yöntemi.
enum TenderBidMethod {
  cashOnly,
  politicsBacked,
  intelBlackmail,
}

/// Yüksek bütçeli ve yüksek pasif getirili kamu ihalesi modeli.
class PublicTenderModel {
  final String id;
  final String title;
  final String subtitle;
  final double baseBidCost;
  final double weeklyPassiveIncome;
  final double weeklyMaintenance;
  final double radarImpact;
  final int prestigeBonus;
  final double? maxAllowedRadar; // Örn. 0.30 => Radar <%30 şartı
  final Color accentColor;
  final IconData icon;
  final String? imagePath;

  const PublicTenderModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.baseBidCost,
    required this.weeklyPassiveIncome,
    required this.weeklyMaintenance,
    required this.radarImpact,
    required this.prestigeBonus,
    this.maxAllowedRadar,
    required this.accentColor,
    required this.icon,
    this.imagePath,
  });

  /// Siyaset desteği aktifse %20 daha düşük maliyetle girilir.
  double costForMethod(TenderBidMethod method) {
    switch (method) {
      case TenderBidMethod.cashOnly:
        return baseBidCost;
      case TenderBidMethod.politicsBacked:
        return baseBidCost * 0.80;
      case TenderBidMethod.intelBlackmail:
        return baseBidCost * 0.65;
    }
  }
}

/// Oyuncunun seçtiği ihale ve teklif yöntemi.
class TenderActionSelection {
  final PublicTenderModel tender;
  final TenderBidMethod method;

  const TenderActionSelection({
    required this.tender,
    required this.method,
  });
}

/// 4 Büyük Kamu & Savunma İhalesi kataloğu.
class TenderCatalog {
  static const List<PublicTenderModel> allTenders = [
    PublicTenderModel(
      id: 'tender_factory_land',
      title: 'Eski Fabrika Arazisi',
      subtitle: 'Sanayi bölgesinde imar dönüşümlü dev arsa işletmesi',
      baseBidCost: 22000.0,
      weeklyPassiveIncome: 950.0,
      weeklyMaintenance: 180.0,
      radarImpact: 0.06,
      prestigeBonus: 45,
      accentColor: Color(0xFF4ADE80),
      icon: Icons.factory_rounded,
      imagePath: 'assets/images/4-eski-fabrika-arazisi.jpg',
    ),
    PublicTenderModel(
      id: 'tender_highway_toll',
      title: 'Otoyol Gişe İşletmesi',
      subtitle: 'Şehirlerarası geçiş ücretlerinden düzenli haftalık nakit akışı',
      baseBidCost: 48000.0,
      weeklyPassiveIncome: 2300.0,
      weeklyMaintenance: 420.0,
      radarImpact: 0.09,
      prestigeBonus: 95,
      accentColor: Color(0xFF38BDF8),
      icon: Icons.add_road_rounded,
      imagePath: 'assets/images/5-otoyol-gise-isletmesi.jpg',
    ),
    PublicTenderModel(
      id: 'tender_port_privatization',
      title: 'Liman Özelleştirmesi',
      subtitle: 'Uluslararası konteyner limanı 20 yıllık işletme imtiyazı',
      baseBidCost: 95000.0,
      weeklyPassiveIncome: 4800.0,
      weeklyMaintenance: 900.0,
      radarImpact: 0.12,
      prestigeBonus: 180,
      accentColor: Color(0xFFD4AF37),
      icon: Icons.directions_boat_filled_rounded,
      imagePath: 'assets/images/6-liman-ozellestirmesi.jpg',
    ),
    PublicTenderModel(
      id: 'tender_defense_logistics',
      title: 'Savunma & Stratejik Lojistik İhalesi',
      subtitle: 'Yüksek güvenlikli zırhlı tedarik ve stratejik üs lojistiği (Radar <%30 zorunlu)',
      baseBidCost: 135000.0,
      weeklyPassiveIncome: 7500.0,
      weeklyMaintenance: 1400.0,
      radarImpact: 0.08,
      prestigeBonus: 260,
      maxAllowedRadar: 0.30,
      accentColor: Color(0xFF2DD4BF),
      icon: Icons.shield_rounded,
      imagePath: 'assets/images/7-savunma-ve-stratejik-lojistik.jpg',
    ),
  ];

  static PublicTenderModel? findById(String id) {
    for (final t in allTenders) {
      if (t.id == id) return t;
    }
    return null;
  }
}
