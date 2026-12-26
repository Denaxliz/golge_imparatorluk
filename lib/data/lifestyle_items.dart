import 'package:material_ui/material_ui.dart';

/// Genişletilmiş Yaşam Bölgesi varlık kategorileri (4 kategori).
enum LifestyleCategory {
  properties,
  vehicles,
  collection,
  staff,
}

extension LifestyleCategoryExtension on LifestyleCategory {
  String get label {
    switch (this) {
      case LifestyleCategory.properties:
        return 'Mülkler & Sığınaklar';
      case LifestyleCategory.vehicles:
        return 'Araçlar & Ulaşım';
      case LifestyleCategory.collection:
        return 'Koleksiyon & Sanat';
      case LifestyleCategory.staff:
        return 'Kişisel Ekip & Koruma';
    }
  }

  String get shortLabel {
    switch (this) {
      case LifestyleCategory.properties:
        return 'Sığınaklar';
      case LifestyleCategory.vehicles:
        return 'Araçlar';
      case LifestyleCategory.collection:
        return 'Koleksiyon';
      case LifestyleCategory.staff:
        return 'Ekip';
    }
  }

  Color get color {
    switch (this) {
      case LifestyleCategory.properties:
        return const Color(0xFF38BDF8);
      case LifestyleCategory.vehicles:
        return const Color(0xFFFF6B6B);
      case LifestyleCategory.collection:
        return const Color(0xFFD4AF37);
      case LifestyleCategory.staff:
        return const Color(0xFF2DD4BF);
    }
  }

  IconData get icon {
    switch (this) {
      case LifestyleCategory.properties:
        return Icons.villa_rounded;
      case LifestyleCategory.vehicles:
        return Icons.directions_car_filled_rounded;
      case LifestyleCategory.collection:
        return Icons.palette_rounded;
      case LifestyleCategory.staff:
        return Icons.shield_rounded;
    }
  }
}

/// Genişletilmiş Yaşam Bölgesi varlık modeli.
/// İkinci el satış oranı (`sellRatio`) varsayılan %80'dir.
class LifestyleItem {
  final String id;
  final String name;
  final LifestyleCategory category;
  final double buyPrice;
  final double weeklyUpkeep;
  final double weeklyIncome;
  final double sellRatio;
  final String bonusDescription;
  final IconData icon;
  final String imagePath;

  // Oyun mekaniğine bağlanan bonus alanları
  final double radarReductionPerWeek; // Örn: 0.015 => haftalık -%1.5 Radar
  final double loyaltyBonusPerWeek; // Örn: 0.01 => haftalık +%1 Sadakat
  final int extraActionPoints; // Örn: 1 => +1 AP / hafta
  final double advisorSalaryDiscount; // Örn: 0.10 => -%10 kurmay maaş indirimi
  final int prestigeBonus;

  const LifestyleItem({
    required this.id,
    required this.name,
    required this.category,
    required this.buyPrice,
    required this.weeklyUpkeep,
    this.weeklyIncome = 0.0,
    this.sellRatio = 0.80,
    required this.bonusDescription,
    required this.icon,
    required this.imagePath,
    this.radarReductionPerWeek = 0.0,
    this.loyaltyBonusPerWeek = 0.0,
    this.extraActionPoints = 0,
    this.advisorSalaryDiscount = 0.0,
    this.prestigeBonus = 0,
  });

  /// İkinci el satış fiyatı (`buyPrice * sellRatio`).
  double get sellPrice => (buyPrice * sellRatio).roundToDouble();

  /// Haftalık net nakit katkısı (gelir - bakım/maaş).
  double get netWeeklyCashflow => weeklyIncome - weeklyUpkeep;
}

/// 4 kategoride toplam 12 genişletilmiş Yaşam Bölgesi varlığı.
class LifestyleItemsCatalog {
  static const List<LifestyleItem> allItems = [
    // 1. Mülkler & Sığınaklar
    LifestyleItem(
      id: 'ls_safe_house',
      name: 'Boğaz İçi Güvenli Ev',
      category: LifestyleCategory.properties,
      buyPrice: 22000.0,
      weeklyUpkeep: 300.0,
      sellRatio: 0.80,
      bonusDescription: 'Haftalık Radar -%1.5 • Prestij +25',
      icon: Icons.home_work_rounded,
      imagePath: 'assets/images/bogaz_ici_guvenli_ev.jpg',
      radarReductionPerWeek: 0.015,
      prestigeBonus: 25,
    ),
    LifestyleItem(
      id: 'ls_penthouse_office',
      name: 'Levent Rezidans Ofis',
      category: LifestyleCategory.properties,
      buyPrice: 45000.0,
      weeklyUpkeep: 480.0,
      weeklyIncome: 1150.0,
      sellRatio: 0.80,
      bonusDescription: '+1.150 TL/hf kira • Sadakat +%1/hf • Prestij +40',
      icon: Icons.apartment_rounded,
      imagePath: 'assets/images/levent_rezidans_ofis.jpg',
      loyaltyBonusPerWeek: 0.01,
      prestigeBonus: 40,
    ),
    LifestyleItem(
      id: 'ls_mountain_villa',
      name: 'Sapanca Gizli Villa',
      category: LifestyleCategory.properties,
      buyPrice: 68000.0,
      weeklyUpkeep: 620.0,
      weeklyIncome: 950.0,
      sellRatio: 0.80,
      bonusDescription:
          'Radar -%2/hf • Kurmay maaşı -%8 • +950 TL/hf • Prestij +60',
      icon: Icons.cabin_rounded,
      imagePath: 'assets/images/sapanca_gizli_villa.jpg',
      radarReductionPerWeek: 0.02,
      advisorSalaryDiscount: 0.08,
      prestigeBonus: 60,
    ),

    // 2. Araçlar & Ulaşım
    LifestyleItem(
      id: 'ls_armored_suv',
      name: 'Zırhlı Konvoy SUV',
      category: LifestyleCategory.vehicles,
      buyPrice: 18500.0,
      weeklyUpkeep: 240.0,
      sellRatio: 0.80,
      bonusDescription: 'Radar -%1/hf • Sadakat +%1/hf • Prestij +22',
      icon: Icons.airport_shuttle_rounded,
      imagePath: 'assets/images/zirhli_konvoy_suv.jpg',
      radarReductionPerWeek: 0.01,
      loyaltyBonusPerWeek: 0.01,
      prestigeBonus: 22,
    ),
    LifestyleItem(
      id: 'ls_executive_heli',
      name: 'VIP Helikopter',
      category: LifestyleCategory.vehicles,
      buyPrice: 95000.0,
      weeklyUpkeep: 1100.0,
      sellRatio: 0.80,
      bonusDescription: '+1 Haftalık AP • Prestij +90',
      icon: Icons.flight_takeoff_rounded,
      imagePath: 'assets/images/vip_helikopter.jpg',
      extraActionPoints: 1,
      prestigeBonus: 90,
    ),
    LifestyleItem(
      id: 'ls_private_jet',
      name: 'Özel İş Jeti Hissesi',
      category: LifestyleCategory.vehicles,
      buyPrice: 160000.0,
      weeklyUpkeep: 1800.0,
      weeklyIncome: 2800.0,
      sellRatio: 0.80,
      bonusDescription:
          '+2.800 TL/hf charter • Radar -%1.5/hf • Sadakat +%1.5/hf',
      icon: Icons.airplanemode_active_rounded,
      imagePath: 'assets/images/ozel_is_jeti.jpg',
      radarReductionPerWeek: 0.015,
      loyaltyBonusPerWeek: 0.015,
      prestigeBonus: 130,
    ),

    // 3. Koleksiyon & Sanat
    LifestyleItem(
      id: 'ls_ottoman_painting',
      name: 'Tarihi Boğaz Tablosu',
      category: LifestyleCategory.collection,
      buyPrice: 16000.0,
      weeklyUpkeep: 80.0,
      weeklyIncome: 320.0,
      sellRatio: 0.80,
      bonusDescription: '+320 TL/hf değer artışı • Sadakat +%1/hf • Prestij +35',
      icon: Icons.brush_rounded,
      imagePath: 'assets/images/tarihi_bogaz_tablosu.jpg',
      loyaltyBonusPerWeek: 0.01,
      prestigeBonus: 35,
    ),
    LifestyleItem(
      id: 'ls_rare_watch',
      name: 'İsviçre Tourbillon Saat',
      category: LifestyleCategory.collection,
      buyPrice: 9500.0,
      weeklyUpkeep: 25.0,
      sellRatio: 0.80,
      bonusDescription: 'Sadakat +%1/hf • Prestij +18',
      icon: Icons.watch_rounded,
      imagePath: 'assets/images/isvicre_tourbillon_saat.jpg',
      loyaltyBonusPerWeek: 0.01,
      prestigeBonus: 18,
    ),
    LifestyleItem(
      id: 'ls_archive_manuscript',
      name: 'Gizli Devlet Arşiv Parçası',
      category: LifestyleCategory.collection,
      buyPrice: 34000.0,
      weeklyUpkeep: 150.0,
      weeklyIncome: 450.0,
      sellRatio: 0.80,
      bonusDescription:
          'Radar -%1.5/hf • Kurmay maaşı -%5 • +450 TL/hf • Prestij +45',
      icon: Icons.menu_book_rounded,
      imagePath: 'assets/images/gizli_devlet_arsiv.jpg',
      radarReductionPerWeek: 0.015,
      advisorSalaryDiscount: 0.05,
      prestigeBonus: 45,
    ),

    // 4. Kişisel Ekip & Koruma
    LifestyleItem(
      id: 'ls_private_driver',
      name: 'Özel Şoför & Eskort',
      category: LifestyleCategory.staff,
      buyPrice: 8000.0,
      weeklyUpkeep: 320.0,
      sellRatio: 0.80,
      bonusDescription: 'Radar -%1/hf • Prestij +12',
      icon: Icons.directions_car_rounded,
      imagePath: 'assets/images/ozel_sofor_eskort.jpg',
      radarReductionPerWeek: 0.01,
      prestigeBonus: 12,
    ),
    LifestyleItem(
      id: 'ls_personal_lawyer',
      name: 'Özel Hukuk Danışmanı',
      category: LifestyleCategory.staff,
      buyPrice: 28000.0,
      weeklyUpkeep: 550.0,
      sellRatio: 0.80,
      bonusDescription: 'Kurmay maaşı -%12 • Radar -%1.5/hf • Prestij +30',
      icon: Icons.gavel_rounded,
      imagePath: 'assets/images/ozel_hukuk_danismani.jpg',
      advisorSalaryDiscount: 0.12,
      radarReductionPerWeek: 0.015,
      prestigeBonus: 30,
    ),
    LifestyleItem(
      id: 'ls_chief_of_staff',
      name: 'Özel Kalem & İletişim Şefi',
      category: LifestyleCategory.staff,
      buyPrice: 42000.0,
      weeklyUpkeep: 750.0,
      sellRatio: 0.80,
      bonusDescription: '+1 Haftalık AP • Sadakat +%1.5/hf • Prestij +45',
      icon: Icons.support_agent_rounded,
      imagePath: 'assets/images/ozel_kalem_sefi.jpg',
      extraActionPoints: 1,
      loyaltyBonusPerWeek: 0.015,
      prestigeBonus: 45,
    ),
  ];

  static LifestyleItem? findById(String id) {
    for (final item in allItems) {
      if (item.id == id) return item;
    }
    return null;
  }

  static List<LifestyleItem> itemsForCategory(LifestyleCategory? category) {
    if (category == null) return allItems;
    return allItems.where((i) => i.category == category).toList();
  }
}
