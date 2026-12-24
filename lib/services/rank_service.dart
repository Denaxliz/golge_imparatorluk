import 'package:material_ui/material_ui.dart';
import 'localization_service.dart';

/// Oyuncunun güncel rütbe / unvan bilgisini taşır.
class RankInfo {
  final int tier; // 0..4
  final String title;
  final String nextRequirementHint;
  final Color color;
  final IconData icon;

  const RankInfo({
    required this.tier,
    required this.title,
    required this.nextRequirementHint,
    required this.color,
    required this.icon,
  });

  bool get isMaxRank => tier >= 4;

  String get localizedTitle =>
      LocalizationService.instance.t('rank_${tier}_title');

  String get localizedNextHint =>
      LocalizationService.instance.t('rank_${tier}_hint');
}

/// Haftalık gelire ve %100 kontrol edilen bölge sayısına göre
/// oyuncunun rütbesini hesaplayan modüler servis.
class RankService {
  static const RankInfo citizen = RankInfo(
    tier: 0,
    title: 'Sıradan Vatandaş',
    nextRequirementHint: 'Sonraki: 350 TL/hf gelir veya 1 bölge kontrolü',
    color: Color(0xFF94A3B8),
    icon: Icons.person_outline_rounded,
  );

  static const RankInfo neighborhoodBaron = RankInfo(
    tier: 1,
    title: 'Mahalle Baronu',
    nextRequirementHint: 'Sonraki: 2.200 TL/hf gelir veya 2 bölge kontrolü',
    color: Color(0xFF4ADE80),
    icon: Icons.storefront_rounded,
  );

  static const RankInfo regionalNetwork = RankInfo(
    tier: 2,
    title: 'Bölge Ağı',
    nextRequirementHint: 'Sonraki: 7.000 TL/hf gelir veya 4 bölge kontrolü',
    color: Color(0xFF38BDF8),
    icon: Icons.hub_rounded,
  );

  static const RankInfo shadowCouncil = RankInfo(
    tier: 3,
    title: 'Gölge Kurul Üyesi',
    nextRequirementHint:
        'Sonraki: 18.000 TL/hf + 5 bölge veya 7 bölge kontrolü',
    color: Color(0xFFC084FC),
    icon: Icons.shield_moon_rounded,
  );

  static const RankInfo emperor = RankInfo(
    tier: 4,
    title: 'İmparator',
    nextRequirementHint: 'Zirve rütbeye ulaştın — tüm ipler senin elinde.',
    color: Color(0xFFD4AF37),
    icon: Icons.workspace_premium_rounded,
  );

  const RankService();

  /// Kademe numarasına (0..4) karşılık gelen rütbe bilgisini döner.
  RankInfo rankByTier(int tier) {
    switch (tier) {
      case 1:
        return neighborhoodBaron;
      case 2:
        return regionalNetwork;
      case 3:
        return shadowCouncil;
      case 4:
        return emperor;
      default:
        return citizen;
    }
  }

  /// Güncel haftalık gelir ve fethedilen bölge sayısına göre rütbeyi döner.
  RankInfo evaluateRank({
    required double weeklyIncome,
    required int conqueredRegionsCount,
  }) {
    if (conqueredRegionsCount >= 7 ||
        (weeklyIncome >= 18000.0 && conqueredRegionsCount >= 5)) {
      return emperor;
    }
    if (weeklyIncome >= 7000.0 || conqueredRegionsCount >= 4) {
      return shadowCouncil;
    }
    if (weeklyIncome >= 2200.0 || conqueredRegionsCount >= 2) {
      return regionalNetwork;
    }
    if (weeklyIncome >= 350.0 || conqueredRegionsCount >= 1) {
      return neighborhoodBaron;
    }
    return citizen;
  }

  /// Bir sonraki rütbeye olan tahmini ilerlemeyi (0.0 - 1.0) hesaplar.
  double progressToNextRank({
    required double weeklyIncome,
    required int conqueredRegionsCount,
  }) {
    final rank = evaluateRank(
      weeklyIncome: weeklyIncome,
      conqueredRegionsCount: conqueredRegionsCount,
    );

    switch (rank.tier) {
      case 0:
        final incomePct = (weeklyIncome / 350.0).clamp(0.0, 1.0);
        final regionPct = (conqueredRegionsCount / 1.0).clamp(0.0, 1.0);
        return incomePct > regionPct ? incomePct : regionPct;
      case 1:
        final incomePct = (weeklyIncome / 2200.0).clamp(0.0, 1.0);
        final regionPct = (conqueredRegionsCount / 2.0).clamp(0.0, 1.0);
        return incomePct > regionPct ? incomePct : regionPct;
      case 2:
        final incomePct = (weeklyIncome / 7000.0).clamp(0.0, 1.0);
        final regionPct = (conqueredRegionsCount / 4.0).clamp(0.0, 1.0);
        return incomePct > regionPct ? incomePct : regionPct;
      case 3:
        final incomePct = (weeklyIncome / 18000.0).clamp(0.0, 1.0);
        final regionPct = (conqueredRegionsCount / 7.0).clamp(0.0, 1.0);
        return incomePct > regionPct ? incomePct : regionPct;
      default:
        return 1.0;
    }
  }
}
