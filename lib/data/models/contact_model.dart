enum ContactLayer { official, underground, boss }

class ContactModel {
  static const double defaultLoyalty = 80.0;
  static const double lowLoyaltyThreshold = 40.0;
  static const double criticalLoyaltyThreshold = 25.0;

  final String id;
  final String name;
  final String role;
  final ContactLayer layer;
  final double bribeCost; // Bağlama / Devralma bedeli (Oyun TL)
  final double radarImpact; // Bağlayınca Devlet Radarı'na etkisi (- azaltır, + artırır)
  final double networkGain; // Gölge Ağı'na katkısı
  final String perk; // Sağladığı avantaj
  final String? imagePath; // Karakter portre görseli (opsiyonel)
  final double upkeep; // Haftalık sus payı / bakım gideri (Oyun TL)
  bool isRecruited;
  double loyalty; // Kişi bazlı sadakat (0..100)
  int lastActionWeek; // Haftalık özel eylemin son kullanıldığı hafta

  ContactModel({
    required this.id,
    required this.name,
    required this.role,
    required this.layer,
    required this.bribeCost,
    required this.radarImpact,
    required this.networkGain,
    required this.perk,
    this.imagePath,
    double? upkeep,
    this.isRecruited = false,
    double loyalty = defaultLoyalty,
    this.lastActionWeek = 0,
  })  : upkeep = upkeep ?? (bribeCost * 0.05).clamp(0.05, 50.0),
        loyalty = loyalty.clamp(0.0, 100.0);

  /// 0.0 - 1.0 arası normalize sadakat oranı (progress bar için).
  double get loyaltyFraction => (loyalty / 100.0).clamp(0.0, 1.0);

  /// Sadakat %40 altına indiğinde "İhanet Riski!" uyarısı verir.
  bool get isLowLoyalty => isRecruited && loyalty < lowLoyaltyThreshold;

  /// Sadakat kritik seviyenin altındaysa sızıntı/ihanet riski doğar.
  bool get isCriticalLoyalty =>
      isRecruited && loyalty < criticalLoyaltyThreshold;

  /// Tek seferlik sus payı bedeli.
  double get hushMoneyCost => (upkeep * 2.5).clamp(0.25, 180.0);

  /// İhanet riskini sıfırlayan Köstebek / Güvenlik Taraması bedeli.
  double get securityScanCost => (upkeep * 1.8).clamp(0.50, 120.0);

  /// İlgili haftada özel eylem henüz kullanılmadıysa true döner.
  bool canUseWeeklyAction(int currentWeek) =>
      isRecruited && lastActionWeek < currentWeek;
}