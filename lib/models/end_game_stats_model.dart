import '../services/alignment_service.dart';
import '../services/localization_service.dart';
import '../services/rank_service.dart';
import 'game_mode_model.dart';

/// Oyun sonu "Gölge Dosyası" (İmparatorluk Karnesi) ekranında gösterilen özet istatistikler.
class EndGameStatsModel {
  final int weeksSurvived;
  final double finalBalance;
  final double peakWealth;
  final RankInfo highestRank;
  final double peakWeeklyIncome;
  final int ownedPropertiesCount;
  final int totalPropertiesCount;
  final int totalUpgradesCount;
  final int recruitedContactsCount;
  final int totalContactsCount;
  final int resolvedCrisesCount;
  final int conqueredRegionsCount;
  final int totalRegionsCount;
  final int rivalHostileMovesCount;
  final int unlockedAchievementsCount;
  final int totalAchievementsCount;
  final double nextRunLoyaltyBonus;
  final GameMode gameMode;
  final PlayerAlignmentInfo? alignmentInfo;

  const EndGameStatsModel({
    required this.weeksSurvived,
    required this.finalBalance,
    this.peakWealth = 0.0,
    required this.highestRank,
    required this.peakWeeklyIncome,
    required this.ownedPropertiesCount,
    required this.totalPropertiesCount,
    required this.totalUpgradesCount,
    required this.recruitedContactsCount,
    required this.totalContactsCount,
    required this.resolvedCrisesCount,
    required this.conqueredRegionsCount,
    required this.totalRegionsCount,
    required this.rivalHostileMovesCount,
    this.unlockedAchievementsCount = 0,
    this.totalAchievementsCount = 12,
    this.nextRunLoyaltyBonus = 0.05,
    required this.gameMode,
    this.alignmentInfo,
  });

  /// Oyuncunun performansına göre "Gölge Dosyası" unvanı üretir.
  String shadowDossierTitle({required bool isVictory}) {
    final en = LocalizationService.instance.isEnglish;
    if (isVictory || conqueredRegionsCount >= totalRegionsCount) {
      return en ? 'True Master of Istanbul' : 'İstanbul\'un Gerçek Sahibi';
    }
    if (peakWealth >= 1000000.0 || highestRank.tier >= 3) {
      return en ? 'Shadow Leader' : 'Gölge Lider';
    }
    if (weeksSurvived >= 20 || resolvedCrisesCount >= 5) {
      return en ? 'Underground Strategist' : 'Yeraltı Stratejisti';
    }
    if (ownedPropertiesCount >= 3 || weeksSurvived >= 8) {
      return en ? 'Street Baron' : 'Sokak Baronu';
    }
    return en ? 'Rising Shadow' : 'Yükselen Gölge';
  }
}
