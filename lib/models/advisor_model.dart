import 'package:material_ui/material_ui.dart';

/// Gölge Kurmaylar Ekibi'ndeki 4 çekirdek sağ kol rolü.
enum AdvisorRole {
  accountant,
  mediaMogul,
  legalMole,
  logisticsChief,
}

/// Oyuncunun kiralayıp Sv.1-5 arası eğitebildiği ve sadakatini yönettiği sağ kol modeli.
class AdvisorModel {
  static const int maxLevel = 5;
  static const double leakRiskThreshold = 30.0;

  final String id;
  final AdvisorRole role;
  final String name;
  final String roleTitle;
  final String perkTemplate;
  final double hireCost;
  final double baseWeeklySalary;
  final Color accentColor;
  final IconData icon;
  final String imagePath;

  bool isHired;
  int level; // 1..5
  double loyalty; // 0..100

  AdvisorModel({
    required this.id,
    required this.role,
    required this.name,
    required this.roleTitle,
    required this.perkTemplate,
    required this.hireCost,
    required this.baseWeeklySalary,
    required this.accentColor,
    required this.icon,
    required this.imagePath,
    this.isHired = false,
    int level = 1,
    double loyalty = 80.0,
  })  : level = level.clamp(1, maxLevel),
        loyalty = loyalty.clamp(0.0, 100.0);

  double get weeklySalary =>
      isHired ? baseWeeklySalary * (1 + (level - 1) * 0.45) : 0.0;

  bool get canPromote => isHired && level < maxLevel;

  double get promoteCost =>
      hireCost * (0.95 * level * (1.0 + (level - 1) * 0.18));

  double get bonusCost => (baseWeeklySalary * 1.5).clamp(280.0, 2800.0);

  bool get hasLeakRisk => isHired && loyalty < leakRiskThreshold;

  String get currentEffectText {
    switch (role) {
      case AdvisorRole.accountant:
        final capPct = level * 18;
        final feePct = (10 - level).clamp(5, 10);
        return 'Aklama +$capPct% • Aklama komisyonu %$feePct';
      case AdvisorRole.mediaMogul:
        final radarCut = (level * 3).clamp(0, 15);
        final prestige = level * 3;
        return 'Radar artışı -%$radarCut (maks %15) • +$prestige Prestij/hf';
      case AdvisorRole.legalMole:
        final cutWeeks = level >= 3 ? 2 : 1;
        final crisisCut = level * 4;
        return 'Kriz cezası -%$crisisCut • Cezaevi -$cutWeeks hf';
      case AdvisorRole.logisticsChief:
        final incPct = level * 4;
        return 'Tüm mülk gelirleri +%$incPct (maks +%20)';
    }
  }

  Map<String, dynamic> toStateJson() => {
        'isHired': isHired,
        'level': level,
        'loyalty': loyalty,
      };

  void applyStateJson(Map<String, dynamic> json) {
    isHired = (json['isHired'] as bool?) ?? false;
    level = ((json['level'] as num?)?.toInt() ?? 1).clamp(1, maxLevel);
    loyalty = ((json['loyalty'] as num?)?.toDouble() ?? 80.0).clamp(0.0, 100.0);
  }
}

/// 4 çekirdek Gölge Kurmayını oluşturur.
class AdvisorCatalog {
  static List<AdvisorModel> createInitialAdvisors() {
    return [
      AdvisorModel(
        id: 'adv_accountant',
        role: AdvisorRole.accountant,
        name: 'Serdar Öztürk',
        roleTitle: 'Mali Müşavir',
        perkTemplate: 'Para aklama kapasitesini artırır, komisyon/fireyi düşürür.',
        hireCost: 2200.0,
        baseWeeklySalary: 220.0,
        accentColor: const Color(0xFF4ADE80),
        icon: Icons.calculate_rounded,
        imagePath: 'assets/images/serdar_ozturk.jpg',
      ),
      AdvisorModel(
        id: 'adv_media',
        role: AdvisorRole.mediaMogul,
        name: 'Nazlı Karahan',
        roleTitle: 'Medya Patronu',
        perkTemplate: 'Radar artışını bastırır ve her hafta Prestij kazandırır.',
        hireCost: 2800.0,
        baseWeeklySalary: 280.0,
        accentColor: const Color(0xFFF472B6),
        icon: Icons.live_tv_rounded,
        imagePath: 'assets/images/nazli_karahan.jpg',
      ),
      AdvisorModel(
        id: 'adv_legal',
        role: AdvisorRole.legalMole,
        name: 'Savcı Emeklisi Tarık',
        roleTitle: 'Hukuk / Emniyet Köstebeği',
        perkTemplate: 'Kriz cezalarını düşürür ve olası cezaevi süresini kısaltır.',
        hireCost: 3400.0,
        baseWeeklySalary: 320.0,
        accentColor: const Color(0xFF38BDF8),
        icon: Icons.gavel_rounded,
        imagePath: 'assets/images/savci_emre.jpg',
      ),
      AdvisorModel(
        id: 'adv_logistics',
        role: AdvisorRole.logisticsChief,
        name: 'Kaptan Murat',
        roleTitle: 'Lojistik Şefi',
        perkTemplate: 'Tüm aktif mülklerin haftalık gelirini seviye başına +%5 artırır.',
        hireCost: 2600.0,
        baseWeeklySalary: 250.0,
        accentColor: const Color(0xFFD4AF37),
        icon: Icons.local_shipping_rounded,
        imagePath: 'assets/images/kaptan_murat.jpg',
      ),
    ];
  }
}
