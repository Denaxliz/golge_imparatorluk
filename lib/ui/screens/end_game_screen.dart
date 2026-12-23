import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../models/end_game_stats_model.dart';
import '../../models/game_mode_model.dart';
import '../../widgets/game_mode_selector.dart';

class EndGameScreen extends StatefulWidget {
  final bool isVictory;
  final String title;
  final String description;
  final EndGameStatsModel stats;
  final ValueChanged<GameMode> onRestart;

  const EndGameScreen({
    super.key,
    required this.isVictory,
    required this.title,
    required this.description,
    required this.stats,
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
    _nextGameMode = widget.stats.gameMode;
  }

  @override
  Widget build(BuildContext context) {
    final accent =
        widget.isVictory ? const Color(0xFFD4AF37) : const Color(0xFFE74C3C);
    final stats = widget.stats;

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
                      widget.isVictory ? 'ZAFER' : 'OYUN BİTTİ',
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

                    // İmparatorluk Karnesi
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141820),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.55),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'İMPARATORLUK KARNESİ',
                                style: TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 1.2,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFD4AF37),
                                ),
                              ),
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
                          const SizedBox(height: 12),
                          const Divider(color: Color(0xFF252D3D), height: 1),
                          const SizedBox(height: 12),
                          _buildReportRow(
                            icon: stats.highestRank.icon,
                            iconColor: stats.highestRank.color,
                            label: 'Ulaşılan En Yüksek Rütbe',
                            value: stats.highestRank.title,
                            valueColor: stats.highestRank.color,
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.trending_up_rounded,
                            iconColor: const Color(0xFF4ADE80),
                            label: 'En Yüksek Haftalık Gelir',
                            value:
                                '+${MoneyFormatter.format(stats.peakWeeklyIncome)}/hf',
                            valueColor: const Color(0xFF4ADE80),
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.account_balance_wallet_outlined,
                            iconColor: const Color(0xFF4ADE80),
                            label: 'Kalan Bakiye',
                            value: MoneyFormatter.format(stats.finalBalance),
                            valueColor: const Color(0xFF4ADE80),
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.domain_rounded,
                            iconColor: const Color(0xFF38BDF8),
                            label: 'Mülk & Yükseltme',
                            value:
                                '${stats.ownedPropertiesCount}/${stats.totalPropertiesCount} Mülk • ${stats.totalUpgradesCount} Yükseltme',
                            valueColor: Colors.white,
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.map_outlined,
                            iconColor: const Color(0xFFD4AF37),
                            label: 'Kontrol Edilen Bölge',
                            value:
                                '${stats.conqueredRegionsCount}/${stats.totalRegionsCount} Bölge',
                            valueColor: const Color(0xFFF3E5AB),
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.groups_rounded,
                            iconColor: const Color(0xFFC084FC),
                            label: 'Bağlanan Kişi & Çözülen Kriz',
                            value:
                                '${stats.recruitedContactsCount}/${stats.totalContactsCount} Kişi • ${stats.resolvedCrisesCount} Kriz',
                            valueColor: Colors.white,
                          ),
                          const SizedBox(height: 9),
                          _buildReportRow(
                            icon: Icons.visibility_rounded,
                            iconColor: const Color(0xFFFF6B6B),
                            label: 'Kuzgun Ailesine Karşı Süre',
                            value:
                                '${stats.weeksSurvived} Hafta • ${stats.rivalHostileMovesCount} Hamle',
                            valueColor: const Color(0xFFE9D5FF),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Yeni Oyun Modu Seçimi
                    GameModeSelector(
                      selectedMode: _nextGameMode,
                      headerTitle: 'YENİ OYUN İÇİN MOD SEÇ',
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
                      onPressed: () => widget.onRestart(_nextGameMode),
                      child: Text(
                        'YENİDEN BAŞLA (${_nextGameMode.shortTag})',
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
