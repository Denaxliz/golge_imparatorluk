import '../services/alignment_service.dart';
import '../services/rank_service.dart';
import 'game_mode_model.dart';

/// Oyun sonu "İmparatorluk Karnesi" ekranında gösterilen özet istatistikler.
class EndGameStatsModel {
  final int weeksSurvived;
  final double finalBalance;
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
  final GameMode gameMode;
  final PlayerAlignmentInfo? alignmentInfo;

  const EndGameStatsModel({
    required this.weeksSurvived,
    required this.finalBalance,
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
    required this.gameMode,
    this.alignmentInfo,
  });
}
