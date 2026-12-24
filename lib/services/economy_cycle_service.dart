import 'package:material_ui/material_ui.dart';
import 'localization_service.dart';

/// Her 8 haftada bir değişen genel ekonomik iklim dönemleri.
enum EconomicCycleType {
  goldenAge,
  recession,
  martialLaw,
}

/// Bir ekonomik dönemin görsel bilgilerini ve oyun içi çarpanlarını taşır.
class EconomicCycleInfo {
  final EconomicCycleType type;
  final String title;
  final String shortTag;
  final String effectSummary;
  final String tickerHeadline;
  final double propertyIncomeMultiplier;
  final double radarGainMultiplier;
  final double blackMarketSellMultiplier;
  final double safeHavenBias;
  final double volatilityMultiplier;
  final Color color;
  final IconData icon;

  const EconomicCycleInfo({
    required this.type,
    required this.title,
    required this.shortTag,
    required this.effectSummary,
    required this.tickerHeadline,
    required this.propertyIncomeMultiplier,
    required this.radarGainMultiplier,
    required this.blackMarketSellMultiplier,
    required this.safeHavenBias,
    required this.volatilityMultiplier,
    required this.color,
    required this.icon,
  });

  String get localizedTitle {
    final loc = LocalizationService.instance;
    switch (type) {
      case EconomicCycleType.goldenAge:
        return loc.t('cycle_golden_title');
      case EconomicCycleType.recession:
        return loc.t('cycle_recession_title');
      case EconomicCycleType.martialLaw:
        return loc.t('cycle_martial_title');
    }
  }

  String get localizedShortTag {
    final loc = LocalizationService.instance;
    switch (type) {
      case EconomicCycleType.goldenAge:
        return loc.t('cycle_golden_short');
      case EconomicCycleType.recession:
        return loc.t('cycle_recession_short');
      case EconomicCycleType.martialLaw:
        return loc.t('cycle_martial_short');
    }
  }

  String get localizedEffectSummary {
    final loc = LocalizationService.instance;
    switch (type) {
      case EconomicCycleType.goldenAge:
        return loc.t('cycle_golden_effect');
      case EconomicCycleType.recession:
        return loc.t('cycle_recession_effect');
      case EconomicCycleType.martialLaw:
        return loc.t('cycle_martial_effect');
    }
  }
}

/// Her 8 haftada bir oyunun ekonomik iklimini (Altın Çağ → Durgunluk → Sıkı Yönetim)
/// hesaplayan modüler servis.
class EconomyCycleService {
  static const int cycleDurationWeeks = 8;

  static const EconomicCycleInfo goldenAge = EconomicCycleInfo(
    type: EconomicCycleType.goldenAge,
    title: 'Altın Çağ',
    shortTag: 'ALTIN ÇAĞ',
    effectSummary: 'Mülk gelirleri +%15 • Piyasa hareketli',
    tickerHeadline:
        'EKONOMİK DÖNGÜ • ALTIN ÇAĞ: Ticaret canlandı, tüm mülk gelirleri +%15 arttı!',
    propertyIncomeMultiplier: 1.15,
    radarGainMultiplier: 1.0,
    blackMarketSellMultiplier: 1.0,
    safeHavenBias: 0.01,
    volatilityMultiplier: 1.25,
    color: Color(0xFFD4AF37),
    icon: Icons.wb_sunny_rounded,
  );

  static const EconomicCycleInfo recession = EconomicCycleInfo(
    type: EconomicCycleType.recession,
    title: 'Durgunluk',
    shortTag: 'DURGUNLUK',
    effectSummary: 'Mülk gelirleri -%10 • Altın & Döviz güvenli liman',
    tickerHeadline:
        'EKONOMİK DÖNGÜ • DURGUNLUK: Mülk gelirleri -%10 daraldı; altın ve döviz güvenli liman olarak yükseliyor.',
    propertyIncomeMultiplier: 0.90,
    radarGainMultiplier: 1.0,
    blackMarketSellMultiplier: 1.0,
    safeHavenBias: 0.04,
    volatilityMultiplier: 0.90,
    color: Color(0xFF60A5FA),
    icon: Icons.ac_unit_rounded,
  );

  static const EconomicCycleInfo martialLaw = EconomicCycleInfo(
    type: EconomicCycleType.martialLaw,
    title: 'Sıkı Yönetim',
    shortTag: 'SIKI YÖNETİM',
    effectSummary: 'Radar artışı +%20 • Kara Borsa satış kârı +%15',
    tickerHeadline:
        'EKONOMİK DÖNGÜ • SIKI YÖNETİM: Denetimler sertleşti (Radar +%20), Kara Borsa kârı +%15 fırladı!',
    propertyIncomeMultiplier: 1.0,
    radarGainMultiplier: 1.20,
    blackMarketSellMultiplier: 1.15,
    safeHavenBias: 0.015,
    volatilityMultiplier: 1.15,
    color: Color(0xFFFF4D4F),
    icon: Icons.gpp_maybe_rounded,
  );

  const EconomyCycleService();

  /// Verilen hafta numarasına karşılık gelen ekonomik dönemi döner.
  EconomicCycleInfo cycleForWeek(int week) {
    final safeWeek = week < 1 ? 1 : week;
    final phase = ((safeWeek - 1) ~/ cycleDurationWeeks) % 3;
    switch (phase) {
      case 1:
        return recession;
      case 2:
        return martialLaw;
      default:
        return goldenAge;
    }
  }

  /// Mevcut ekonomik dönemin bitmesine kaç hafta kaldığını döner (1..8).
  int weeksRemainingInCycle(int week) {
    final safeWeek = week < 1 ? 1 : week;
    return cycleDurationWeeks - ((safeWeek - 1) % cycleDurationWeeks);
  }
}
