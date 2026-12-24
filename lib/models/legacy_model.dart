/// Hesap geneli (tüm kayıt slotlarından bağımsız) Miras & İkinci Nesil (New Game+) modeli.
class LegacyModel {
  final int legacyLevel;
  final double legacyNetworkBonus; // Örn: 0.05 = +%5 Başlangıç Ağı
  final int legacyStartApBonus; // Yeni oyuna başlarken ek AP bonusu
  final double legacyCashBonus; // Örn: +10.000 TL Miras Fonu
  final bool hasConqueredHardMode; // Karanlık / Zor Mod Fatihi rozeti

  const LegacyModel({
    this.legacyLevel = 0,
    this.legacyNetworkBonus = 0.0,
    this.legacyStartApBonus = 0,
    this.legacyCashBonus = 0.0,
    this.hasConqueredHardMode = false,
  });

  bool get hasLegacy => legacyLevel > 0;

  String get generationLabel =>
      legacyLevel <= 0 ? '1. Nesil (Kurucu)' : '${legacyLevel + 1}. Nesil Varis';

  LegacyModel withHardModeConquered() {
    if (hasConqueredHardMode) return this;
    return LegacyModel(
      legacyLevel: legacyLevel,
      legacyNetworkBonus: legacyNetworkBonus,
      legacyStartApBonus: legacyStartApBonus,
      legacyCashBonus: legacyCashBonus,
      hasConqueredHardMode: true,
    );
  }

  LegacyModel nextGeneration() {
    final nextLevel = legacyLevel + 1;
    final nextNetwork = (nextLevel * 0.05).clamp(0.0, 0.25);
    final nextCash = nextLevel * 10000.0;
    final nextAp = nextLevel >= 2 ? (nextLevel >= 4 ? 2 : 1) : 0;
    return LegacyModel(
      legacyLevel: nextLevel,
      legacyNetworkBonus: nextNetwork,
      legacyStartApBonus: nextAp,
      legacyCashBonus: nextCash,
      hasConqueredHardMode: hasConqueredHardMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'legacyLevel': legacyLevel,
        'legacyNetworkBonus': legacyNetworkBonus,
        'legacyStartApBonus': legacyStartApBonus,
        'legacyCashBonus': legacyCashBonus,
        'hasConqueredHardMode': hasConqueredHardMode,
      };

  factory LegacyModel.fromJson(Map<String, dynamic> json) {
    return LegacyModel(
      legacyLevel: (json['legacyLevel'] as num?)?.toInt() ?? 0,
      legacyNetworkBonus:
          (json['legacyNetworkBonus'] as num?)?.toDouble() ?? 0.0,
      legacyStartApBonus: (json['legacyStartApBonus'] as num?)?.toInt() ?? 0,
      legacyCashBonus: (json['legacyCashBonus'] as num?)?.toDouble() ?? 0.0,
      hasConqueredHardMode: (json['hasConqueredHardMode'] as bool?) ?? false,
    );
  }
}
