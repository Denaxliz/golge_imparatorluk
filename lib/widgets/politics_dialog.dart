import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/politics_model.dart';
import 'dialog_cover_banner.dart';

/// Oyuncunun 8 haftalık seçim döngüsünde gölgeden aday fonlayabildiği
/// "SİYASET MASASI" penceresi.
class PoliticsDialog extends StatelessWidget {
  final int currentWeek;
  final double currentBalance;
  final double currentNetwork;
  final int actionPoints;
  final PoliticsStateModel state;

  const PoliticsDialog({
    super.key,
    required this.currentWeek,
    required this.currentBalance,
    required this.currentNetwork,
    required this.actionPoints,
    required this.state,
  });

  /// Kullanıcı bir adayı fonlamayı seçerse o adayı, kapatırsa `null` döner.
  static Future<PoliticalCandidateType?> show(
    BuildContext context, {
    required int currentWeek,
    required double currentBalance,
    required double currentNetwork,
    required int actionPoints,
    required PoliticsStateModel state,
  }) {
    return showDialog<PoliticalCandidateType>(
      context: context,
      barrierDismissible: true,
      builder: (_) => PoliticsDialog(
        currentWeek: currentWeek,
        currentBalance: currentBalance,
        currentNetwork: currentNetwork,
        actionPoints: actionPoints,
        state: state,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weeksLeft = state.weeksUntilNextElection(currentWeek);
    final hasActiveTerm = state.hasActiveTermAt(currentWeek);
    final hasAp = actionPoints > 0;
    final canAfford = hasAp &&
        currentBalance >= PoliticsStateModel.fundingCashCost &&
        currentNetwork >= PoliticsStateModel.fundingNetworkCost;
    final maxH = MediaQuery.sizeOf(context).height * 0.88;

    return Dialog(
      backgroundColor: const Color(0xFF10131C),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.72),
          width: 1.4,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 440, maxHeight: maxH),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DialogCoverBanner(
                imagePath: FeatureCoverAssets.politics,
                badgeText: 'SİYASET MASASI',
                rightBadgeText: 'SEÇİME $weeksLeft HF',
                title: 'Gölge Seçim Fonu',
                subtitle: 'Her 8 haftada bir sandık • İktidarı perde arkasından belirle',
                accentColor: const Color(0xFFD4AF37),
                fallbackIcon: Icons.how_to_vote_rounded,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Mevcut İktidar Etkisi (varsa)
                    if (hasActiveTerm) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: (state.didWinActiveTerm
                                  ? const Color(0xFF4ADE80)
                                  : const Color(0xFFFF4D4F))
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: (state.didWinActiveTerm
                                    ? const Color(0xFF4ADE80)
                                    : const Color(0xFFFF4D4F))
                                .withValues(alpha: 0.65),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.didWinActiveTerm
                                  ? 'AKTİF İKTİDAR BONUSU (${state.activeTermUntilWeek - currentWeek + 1} hf kaldı)'
                                  : 'SEÇİM KAYBI BASKISI (${state.activeTermUntilWeek - currentWeek + 1} hf kaldı)',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: state.didWinActiveTerm
                                    ? const Color(0xFF4ADE80)
                                    : const Color(0xFFFF6B6B),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              state.didWinActiveTerm
                                  ? state.activeResultCandidate!.winBonusSummary
                                  : state.activeResultCandidate!
                                      .lossPenaltySummary,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    const Text(
                      'Gölgede kalarak bir adayı gizlice fonla. Her fonlama kazanma şansını artırır:',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white60,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),

                    for (final candidate in PoliticalCandidateType.values) ...[
                      _buildCandidateCard(
                        context,
                        candidate: candidate,
                        canAfford: canAfford,
                      ),
                      if (candidate != PoliticalCandidateType.values.last)
                        const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 14),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Color(0xFF31394D)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(null),
                      child: const Text('Kapat'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCandidateCard(
    BuildContext context, {
    required PoliticalCandidateType candidate,
    required bool canAfford,
  }) {
    final isBacked = state.fundedCandidate == candidate && state.fundingCount > 0;
    final accent = candidate.color;
    final winPct = isBacked ? (state.estimatedWinChance * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF151925),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isBacked
              ? accent.withValues(alpha: 0.9)
              : const Color(0xFF283145),
          width: isBacked ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(candidate.icon, size: 19, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      candidate.candidateName,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      candidate.archetypeTitle,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
              if (isBacked)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: accent),
                  ),
                  child: Text(
                    'ŞANS: %$winPct',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: accent,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '✓ Kazanır: ${candidate.winBonusSummary}',
            style: const TextStyle(fontSize: 10.5, color: Color(0xFF86EFAC)),
          ),
          const SizedBox(height: 2),
          Text(
            '✕ Kaybeder: ${candidate.lossPenaltySummary}',
            style: const TextStyle(fontSize: 10, color: Color(0xFFFF8A8A)),
          ),
          const SizedBox(height: 9),
          SizedBox(
            height: 33,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    canAfford ? accent : const Color(0xFF252C3A),
                foregroundColor: canAfford ? Colors.black : Colors.white38,
                disabledBackgroundColor: const Color(0xFF252C3A),
                disabledForegroundColor: Colors.white38,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed:
                  canAfford ? () => Navigator.of(context).pop(candidate) : null,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  actionPoints <= 0
                      ? 'Yetersiz Hamle Hakkı (1 AP Gerekir)'
                      : (isBacked
                          ? 'Desteği Artır (${state.fundingCount}x) • 1 AP + ${MoneyFormatter.formatTl(PoliticsStateModel.fundingCashCost)} + %3 Ağ'
                          : 'Gizlice Fonla • 1 AP + ${MoneyFormatter.formatTl(PoliticsStateModel.fundingCashCost)} + %3 Ağ'),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
