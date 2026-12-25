import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../data/models/region_model.dart';
import '../models/municipality_model.dart';
import '../models/politics_model.dart';
import '../services/localization_service.dart';
import 'dialog_cover_banner.dart';
import 'tactile_card.dart';

/// Oyuncunun 8 haftalık seçim döngüsünde gölgeden aday fonlayabildiği
/// "SİYASET MASASI" penceresi.
class PoliticsDialog extends StatelessWidget {
  final int currentWeek;
  final double currentBalance;
  final double currentNetwork;
  final int actionPoints;
  final PoliticsStateModel state;
  final List<RegionModel> regions;

  const PoliticsDialog({
    super.key,
    required this.currentWeek,
    required this.currentBalance,
    required this.currentNetwork,
    required this.actionPoints,
    required this.state,
    this.regions = const [],
  });

  /// Kullanıcı bir adayı fonlamayı seçerse o adayı, kapatırsa `null` döner.
  static Future<PoliticalCandidateType?> show(
    BuildContext context, {
    required int currentWeek,
    required double currentBalance,
    required double currentNetwork,
    required int actionPoints,
    required PoliticsStateModel state,
    List<RegionModel> regions = const [],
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
        regions: regions,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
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
                imagePath: FeatureCoverAssets.electionFund,
                badgeText: loc.t('politics_badge'),
                rightBadgeText:
                    loc.tf('politics_weeks_left', {'weeks': '$weeksLeft'}),
                title: loc.t('politics_title'),
                subtitle: loc.t('politics_subtitle'),
                accentColor: const Color(0xFFD4AF37),
                fallbackIcon: Icons.how_to_vote_rounded,
                height: 136,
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
                                  ? loc.tf('politics_win_term', {
                                      'weeks':
                                          '${state.activeTermUntilWeek - currentWeek + 1}',
                                    })
                                  : loc.tf('politics_loss_term', {
                                      'weeks':
                                          '${state.activeTermUntilWeek - currentWeek + 1}',
                                    }),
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

                    Text(
                      loc.t('politics_intro'),
                      style: const TextStyle(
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
                    if (regions.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _buildMunicipalitySection(),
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
                      child: Text(loc.t('close')),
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

  Widget _buildMunicipalitySection() {
    final loc = LocalizationService.instance;
    final unlocked = regions
        .where((r) => currentNetwork >= r.requiredNetwork)
        .toList();
    final displayList = unlocked.isNotEmpty ? unlocked : regions.take(2).toList();

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF141925),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF2DD4BF).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_city_rounded,
                size: 15,
                color: Color(0xFF2DD4BF),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  loc.t('muni_header'),
                  style: const TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 0.9,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2DD4BF),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            loc.t('muni_desc'),
            style: const TextStyle(fontSize: 9.6, color: Colors.white60, height: 1.3),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < displayList.length; i++) ...[
            Builder(
              builder: (_) {
                final r = displayList[i];
                final relColor =
                    MunicipalityHelper.statusColor(r.municipalityRelation);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            r.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.8,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Text(
                          '%${r.municipalityPercent} • ${MunicipalityHelper.statusLabel(r.municipalityRelation)}',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: relColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: r.municipalityRelation.clamp(0.0, 1.0),
                        minHeight: 4.5,
                        backgroundColor: const Color(0xFF0C1018),
                        valueColor: AlwaysStoppedAnimation<Color>(relColor),
                      ),
                    ),
                  ],
                );
              },
            ),
            if (i < displayList.length - 1) const SizedBox(height: 7),
          ],
        ],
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
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: accent.withValues(alpha: isBacked ? 0.9 : 0.5),
                    width: 1.2,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  candidate.imagePath,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorBuilder: (_, _, _) => Icon(
                    candidate.icon,
                    size: 22,
                    color: accent,
                  ),
                ),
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
              onPressed: canAfford
                  ? () {
                      AppHaptics.medium();
                      Navigator.of(context).pop(candidate);
                    }
                  : null,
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
