/// Hesap geneli (tüm kayıt slotlarından bağımsız) Miras & İkinci Nesil (New Game+) modeli.
class LegacyModel {
  final int legacyLevel;
  final double legacyNetworkBonus; // Örn: 0.05 = +%5 Başlangıç Ağı
  final double legacyLoyaltyBonus; // Örn: 0.05 = +%5 Başlangıç Sadakati ("Eski Bağlantılar")
  final int legacyStartApBonus; // Yeni oyuna başlarken ek AP bonusu
  final double legacyCashBonus; // Örn: +10.000 TL Miras Fonu
  final int completedRuns; // Tamamlanan (zafer veya yenilgi) oyun sayısı
  final bool hasConqueredHardMode; // Karanlık / Zor Mod Fatihi rozeti

  const LegacyModel({
    this.legacyLevel = 0,
    this.legacyNetworkBonus = 0.0,
    this.legacyLoyaltyBonus = 0.0,
    this.legacyStartApBonus = 0,
    this.legacyCashBonus = 0.0,
    this.completedRuns = 0,
    this.hasConqueredHardMode = false,
  });

  bool get hasLegacy =>
      legacyLevel > 0 || legacyLoyaltyBonus > 0.0 || completedRuns > 0;

  String get generationLabel =>
      legacyLevel <= 0 ? '1. Nesil (Kurucu)' : '${legacyLevel + 1}. Nesil Varis';

  LegacyModel withHardModeConquered() {
    if (hasConqueredHardMode) return this;
    return LegacyModel(
      legacyLevel: legacyLevel,
      legacyNetworkBonus: legacyNetworkBonus,
      legacyLoyaltyBonus: legacyLoyaltyBonus,
      legacyStartApBonus: legacyStartApBonus,
      legacyCashBonus: legacyCashBonus,
      completedRuns: completedRuns,
      hasConqueredHardMode: true,
    );
  }

  /// Bir oyun bittiğinde (zafer veya iflas) kalıcı New Game+ "Eski Bağlantılar"
  /// sadakat bonusunu (+%5, maks +%15) açar/günceller.
  LegacyModel withCompletedRun({required bool isVictory}) {
    final nextRuns = completedRuns + 1;
    final nextLoyalty = (legacyLoyaltyBonus + 0.05).clamp(0.05, 0.15);
    final nextNetwork = isVictory
        ? (legacyNetworkBonus < 0.05 ? 0.05 : legacyNetworkBonus)
        : legacyNetworkBonus;
    return LegacyModel(
      legacyLevel: legacyLevel,
      legacyNetworkBonus: nextNetwork,
      legacyLoyaltyBonus: nextLoyalty,
      legacyStartApBonus: legacyStartApBonus,
      legacyCashBonus: legacyCashBonus,
      completedRuns: nextRuns,
      hasConqueredHardMode: hasConqueredHardMode,
    );
  }

  LegacyModel nextGeneration() {
    final nextLevel = legacyLevel + 1;
    final nextNetwork = (nextLevel * 0.05).clamp(0.0, 0.25);
    final nextLoyalty =
        (legacyLoyaltyBonus < 0.05 ? 0.05 : legacyLoyaltyBonus + 0.03)
            .clamp(0.05, 0.20);
    final nextCash = nextLevel * 10000.0;
    final nextAp = nextLevel >= 2 ? (nextLevel >= 4 ? 2 : 1) : 0;
    return LegacyModel(
      legacyLevel: nextLevel,
      legacyNetworkBonus: nextNetwork,
      legacyLoyaltyBonus: nextLoyalty,
      legacyStartApBonus: nextAp,
      legacyCashBonus: nextCash,
      completedRuns: completedRuns + 1,
      hasConqueredHardMode: hasConqueredHardMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'legacyLevel': legacyLevel,
        'legacyNetworkBonus': legacyNetworkBonus,
        'legacyLoyaltyBonus': legacyLoyaltyBonus,
        'legacyStartApBonus': legacyStartApBonus,
        'legacyCashBonus': legacyCashBonus,
        'completedRuns': completedRuns,
        'hasConqueredHardMode': hasConqueredHardMode,
      };

  factory LegacyModel.fromJson(Map<String, dynamic> json) {
    return LegacyModel(
      legacyLevel: (json['legacyLevel'] as num?)?.toInt() ?? 0,
      legacyNetworkBonus:
          (json['legacyNetworkBonus'] as num?)?.toDouble() ?? 0.0,
      legacyLoyaltyBonus:
          (json['legacyLoyaltyBonus'] as num?)?.toDouble() ?? 0.0,
      legacyStartApBonus: (json['legacyStartApBonus'] as num?)?.toInt() ?? 0,
      legacyCashBonus: (json['legacyCashBonus'] as num?)?.toDouble() ?? 0.0,
      completedRuns: (json['completedRuns'] as num?)?.toInt() ?? 0,
      hasConqueredHardMode: (json['hasConqueredHardMode'] as bool?) ?? false,
    );
  }
}
