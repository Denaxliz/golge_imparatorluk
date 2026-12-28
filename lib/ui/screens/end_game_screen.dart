import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../models/end_game_stats_model.dart';
import '../../models/game_mode_model.dart';
import '../../services/localization_service.dart';
import '../../widgets/game_mode_selector.dart';
import '../../widgets/tactile_card.dart';

class EndGameScreen extends StatefulWidget {
  final bool isVictory;
  final String title;
  final String description;
  final EndGameStatsModel stats;
  final ModeUnlockProgress modeUnlockProgress;
  final bool isVip;
  final VoidCallback? onOpenVipStore;
  final ValueChanged<GameMode> onRestart;

  const EndGameScreen({
    super.key,
    required this.isVictory,
    required this.title,
    required this.description,
    required this.stats,
    this.modeUnlockProgress = const ModeUnlockProgress(),
    this.isVip = false,
    this.onOpenVipStore,
    required this.onRestart,
  });

  @override
  State<EndGameScreen> createState() => _EndGameScreenState();
}

class _EndGameScreenState extends State<EndGameScreen> {
  late GameMode _nextGameMode;

  @override
  void initState() {
    super.initState();
    _nextGameMode = widget.modeUnlockProgress
            .isModeUnlocked(widget.stats.gameMode, isVip: widget.isVip)
        ? widget.stats.gameMode
        : GameMode.standard;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocalizationService.instance;
    final accent =
        widget.isVictory ? const Color(0xFFD4AF37) : const Color(0xFFE74C3C);
    final stats = widget.stats;
    final isDarkModeConqueror =
        widget.isVictory && stats.gameMode == GameMode.hard;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      (constraints.maxHeight - 40).clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      widget.isVictory ? Icons.workspace_premium : Icons.gavel,
                      size: 64,
                      color: accent,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.isVictory
                          ? l10n.t('end_victory')
                          : l10n.t('end_game_over'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 2.5,
                        color: accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (isDarkModeConqueror) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF3A1216), Color(0xFF2B200B)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFFF4D4F),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF4D4F)
                                  .withValues(alpha: 0.35),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 18,
                                  color: Color(0xFFFF6B6B),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.t('dark_mode_conqueror'),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    letterSpacing: 1.4,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFFD4AF37),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.t('dark_mode_conqueror_sub'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Text(
                      widget.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // İmparatorluk Karnesi ("GÖLGE DOSYASI")
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141820),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.65),
                          width: 1.3,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    l10n.isEnglish
                                        ? 'SHADOW DOSSIER • REPORT'
                                        : 'GÖLGE DOSYASI • KARNE',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10.8,
                                      letterSpacing: 1.0,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFFD4AF37),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: stats.gameMode.accentColor
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: stats.gameMode.accentColor
                                        .withValues(alpha: 0.65),
                                  ),
                                ),
                                child: Text(
                                  stats.gameMode.title,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: stats.gameMode.accentColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // Kazanılan Gölge Dosyası Unvanı
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  accent.withValues(alpha: 0.20),
                                  const Color(0xFF10131C),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.65),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.military_tech_rounded,
                                  size: 20,
                                  color: accent,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.isEnglish
                                            ? 'EARNED DOSSIER TITLE'
                                            : 'KAZANILAN GÖLGE UNVANI',
                                        style: const TextStyle(
                                          fontSize: 8.5,
                                          letterSpacing: 1.0,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white54,
                                        ),
                                      ),
                                      Text(
                                        stats.shadowDossierTitle(
                                          isVictory: widget.isVictory,
                                        ),
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
                                          color: accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Divider(color: Color(0xFF252D3D), height: 1),
                          const SizedBox(height: 12),
                          _buildReportRow(
                            icon: Icons.calendar_today_rounded,
                            iconColor: const Color(0xFF38BDF8),
                            label: l10n.isEnglish
                                ? 'Weeks Survived'
                                : 'Hayatta Kalınan Hafta',
                            value:
                                '${stats.weeksSurvived} ${l10n.isEnglish ? "Wks" : "Hafta"}',
                            valueColor: Colors.white,
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.diamond_rounded,
                            iconColor: const Color(0xFFD4AF37),
                            label: l10n.isEnglish
                                ? 'Peak Wealth Reached'
                                : 'Ulaşılan En Yüksek Servet',
                            value: MoneyFormatter.formatTl(
                              stats.peakWealth > stats.finalBalance
                                  ? stats.peakWealth
                                  : stats.finalBalance,
                            ),
                            valueColor: const Color(0xFFF3E5AB),
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.emoji_events_rounded,
                            iconColor: const Color(0xFF4ADE80),
                            label: l10n.isEnglish
                                ? 'Achievements Unlocked'
                                : 'Kazanılan Başarımlar',
                            value:
                                '${stats.unlockedAchievementsCount} / ${stats.totalAchievementsCount}',
                            valueColor: const Color(0xFF4ADE80),
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: stats.highestRank.icon,
                            iconColor: stats.highestRank.color,
                            label: l10n.t('end_highest_rank'),
                            value: stats.highestRank.localizedTitle,
                            valueColor: stats.highestRank.color,
                          ),
                          if (stats.alignmentInfo != null) ...[
                            const SizedBox(height: 9),
                            _buildReportRow(
                              icon: stats.alignmentInfo!.icon,
                              iconColor: stats.alignmentInfo!.color,
                              label: l10n.t('profile_alignment_header'),
                              value: stats.alignmentInfo!.title,
                              valueColor: stats.alignmentInfo!.color,
                            ),
                          ],
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.trending_up_rounded,
                            iconColor: const Color(0xFF4ADE80),
                            label: l10n.t('end_peak_income'),
                            value:
                                '+${MoneyFormatter.format(stats.peakWeeklyIncome)}${l10n.perWeekSuffix}',
                            valueColor: const Color(0xFF4ADE80),
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.account_balance_wallet_outlined,
                            iconColor: const Color(0xFF4ADE80),
                            label: l10n.t('end_remaining_balance'),
                            value: MoneyFormatter.format(stats.finalBalance),
                            valueColor: const Color(0xFF4ADE80),
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.domain_rounded,
                            iconColor: const Color(0xFF38BDF8),
                            label: l10n.t('end_properties_upgrades'),
                            value:
                                '${stats.ownedPropertiesCount}/${stats.totalPropertiesCount} • ${stats.totalUpgradesCount} Sv.',
                            valueColor: Colors.white,
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.map_outlined,
                            iconColor: const Color(0xFFD4AF37),
                            label: l10n.t('end_conquered_regions'),
                            value:
                                '${stats.conqueredRegionsCount}/${stats.totalRegionsCount}',
                            valueColor: const Color(0xFFF3E5AB),
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.groups_rounded,
                            iconColor: const Color(0xFFC084FC),
                            label: l10n.t('end_contacts_crises'),
                            value:
                                '${stats.recruitedContactsCount}/${stats.totalContactsCount} • ${stats.resolvedCrisesCount}',
                            valueColor: Colors.white,
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.visibility_rounded,
                            iconColor: const Color(0xFFFF6B6B),
                            label: l10n.t('end_rival_duration'),
                            value: l10n.isEnglish
                                ? '${stats.weeksSurvived} wk • ${stats.rivalHostileMovesCount} moves'
                                : '${stats.weeksSurvived} hf • ${stats.rivalHostileMovesCount} hamle',
                            valueColor: const Color(0xFFE9D5FF),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // New Game+ Eski Bağlantılar Bonusu Kartı
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF15241D), Color(0xFF131924)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF4ADE80).withValues(alpha: 0.65),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 18,
                            color: Color(0xFF4ADE80),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.isEnglish
                                      ? 'NEW GAME+ BONUS UNLOCKED'
                                      : 'NEW GAME+ MİRAS BONUSU AÇILDI',
                                  style: const TextStyle(
                                    fontSize: 9.2,
                                    letterSpacing: 0.9,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF4ADE80),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.isEnglish
                                      ? 'Old Connections: +${(stats.nextRunLoyaltyBonus * 100).round()}% starting loyalty in your next empire!'
                                      : 'Eski Bağlantılar: Yeni oyuna +%${(stats.nextRunLoyaltyBonus * 100).round()} başlangıç sadakatiyle başlayacaksın!',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Yeni Oyun Modu Seçimi
                    GameModeSelector(
                      selectedMode: _nextGameMode,
                      unlockProgress: widget.modeUnlockProgress,
                      isVip: widget.isVip,
                      onOpenVipStore: widget.onOpenVipStore,
                      headerTitle: l10n.t('end_select_next_mode'),
                      onModeSelected: (mode) {
                        setState(() => _nextGameMode = mode);
                      },
                    ),
                    const SizedBox(height: 18),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        AppHaptics.medium();
                        widget.onRestart(_nextGameMode);
                      },
                      child: Text(
                        '${l10n.t('end_restart')} (${_nextGameMode.shortTag})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildReportRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 5,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
