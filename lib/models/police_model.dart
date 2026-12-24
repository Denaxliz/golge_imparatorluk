import 'package:material_ui/material_ui.dart';

/// Bölge Emniyet / Asayiş İlişkisi (0..100) ve haftalık "Rakibe İhbar Et (Şafak Operasyonu)"
/// mekaniğini yöneten veri modeli.
class PoliceRelationModel {
  static const int defaultRelation = 20;
  static const int raidShieldThreshold = 40;
  static const int rivalTipOffThreshold = 60;
  static const int strongShieldThreshold = 75;
  static const double donationCost = 1200.0;
  static const double tipOffCost = 1500.0;

  int relation; // 0..100
  int lastRivalTipOffWeek;
  int lastDonationWeek;

  PoliceRelationModel({
    int relation = defaultRelation,
    this.lastRivalTipOffWeek = 0,
    this.lastDonationWeek = 0,
  }) : relation = relation.clamp(0, 100);

  double get fraction => (relation / 100.0).clamp(0.0, 1.0);

  bool get canUseRivalTipOff => relation >= rivalTipOffThreshold;

  bool isTipOffReady(int currentWeek) =>
      canUseRivalTipOff && lastRivalTipOffWeek < currentWeek;

  bool isDonationReady(int currentWeek) => lastDonationWeek < currentWeek;

  /// Emniyet ilişkisi yüksekse şafak operasyonu / radar artış riski düşer.
  double get radarGainMultiplier {
    if (relation >= strongShieldThreshold) return 0.82;
    if (relation >= raidShieldThreshold) return 0.90;
    return 1.0;
  }

  /// Emniyet puanı %60+ ise cezaevine düşme süresi 1 hafta kısalır.
  int get prisonWeeksReduction => relation >= rivalTipOffThreshold ? 1 : 0;

  Color get statusColor {
    if (relation >= rivalTipOffThreshold) return const Color(0xFF38BDF8);
    if (relation >= raidShieldThreshold) return const Color(0xFF4ADE80);
    return const Color(0xFFF59E0B);
  }

  String get statusLabel {
    if (relation >= strongShieldThreshold) {
      return 'GÜÇLÜ ASAYİŞ KALKANI • BASKIN RİSKİ DÜŞÜK';
    }
    if (relation >= rivalTipOffThreshold) {
      return 'ŞAFAK İHBARI AÇIK (%60+)';
    }
    if (relation >= raidShieldThreshold) {
      return 'BASKIN RİSKİ AZALDI';
    }
    return 'STANDART DENETİM';
  }

  Map<String, dynamic> toJson() => {
        'relation': relation,
        'lastRivalTipOffWeek': lastRivalTipOffWeek,
        'lastDonationWeek': lastDonationWeek,
      };

  factory PoliceRelationModel.fromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return PoliceRelationModel();
    return PoliceRelationModel(
      relation: (raw['relation'] as num?)?.toInt() ?? defaultRelation,
      lastRivalTipOffWeek:
          (raw['lastRivalTipOffWeek'] as num?)?.toInt() ?? 0,
      lastDonationWeek: (raw['lastDonationWeek'] as num?)?.toInt() ?? 0,
    );
  }
}
