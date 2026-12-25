import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';

/// Özel davet / parti türleri.
enum PartyEventType {
  residenceDinner,
  yachtVipParty,
}

/// Bir özel davet veya yat partisinin maliyet ve etki özellikleri.
class PartyEventSpec {
  final PartyEventType type;
  final String title;
  final String subtitle;
  final String venueRequirementLabel;
  final double cost;
  final int prestigeGain;
  final double contactLoyaltyGain;
  final double relationshipAffectionGain;
  final double globalLoyaltyGain;
  final double radarRisk;
  final IconData icon;
  final Color accentColor;
  final String imagePath;
  final String tabloidHeadline;

  const PartyEventSpec({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.venueRequirementLabel,
    required this.cost,
    required this.prestigeGain,
    required this.contactLoyaltyGain,
    required this.relationshipAffectionGain,
    required this.globalLoyaltyGain,
    required this.radarRisk,
    required this.icon,
    required this.accentColor,
    required this.imagePath,
    required this.tabloidHeadline,
  });

  static const PartyEventSpec residenceDinner = PartyEventSpec(
    type: PartyEventType.residenceDinner,
    title: 'Konutta Özel Davet',
    subtitle: 'Seçkin konuklar için kapalı kapılar ardında şık davet gecesi.',
    venueRequirementLabel: 'En az 1 Lüks Ev (Konut)',
    cost: 1200.0,
    prestigeGain: 15,
    contactLoyaltyGain: 10.0,
    relationshipAffectionGain: 14.0,
    globalLoyaltyGain: 0.03,
    radarRisk: 0.03,
    icon: Icons.villa_rounded,
    accentColor: Color(0xFF38BDF8),
    imagePath: 'assets/images/konut_davet.png',
    tabloidHeadline:
        'CEMİYET KULİSİ: Boğaz\'daki gizli davette siyaset, finans ve sosyete bir araya geldi!',
  );

  static const PartyEventSpec yachtVipParty = PartyEventSpec(
    type: PartyEventType.yachtVipParty,
    title: 'Yatta VIP Parti',
    subtitle: 'Açık denizde gün batımı daveti • Yüksek Prestij ve Sadakat artışı.',
    venueRequirementLabel: 'En az 1 Lüks Yat',
    cost: 2400.0,
    prestigeGain: 30,
    contactLoyaltyGain: 16.0,
    relationshipAffectionGain: 22.0,
    globalLoyaltyGain: 0.05,
    radarRisk: 0.05,
    icon: Icons.sailing_rounded,
    accentColor: Color(0xFF2DD4BF),
    imagePath: 'assets/images/yat_parti.png',
    tabloidHeadline:
        'MAGAZİN MANŞETİ: Boğaz sularındaki VIP yat partisi tüm gece şehrin gündemindeydi!',
  );

  static const List<PartyEventSpec> allSpecs = [
    residenceDinner,
    yachtVipParty,
  ];
}

/// Oyuncunun lüks evi veya yatı olduğunda haftada 1 kez özel davet/parti
/// düzenlemesini sağlayan pencere.
class PartyEventDialog extends StatelessWidget {
  final double currentBalance;
  final int actionPoints;
  final bool ownsHouse;
  final bool ownsYacht;
  final int recruitedContactsCount;
  final int activeRelationshipsCount;
  final double radarGainMultiplier;

  const PartyEventDialog({
    super.key,
    required this.currentBalance,
    required this.actionPoints,
    required this.ownsHouse,
    required this.ownsYacht,
    required this.recruitedContactsCount,
    required this.activeRelationshipsCount,
    this.radarGainMultiplier = 1.0,
  });

  static Future<PartyEventSpec?> show(
    BuildContext context, {
    required double currentBalance,
    required int actionPoints,
    required bool ownsHouse,
    required bool ownsYacht,
    required int recruitedContactsCount,
    required int activeRelationshipsCount,
    double radarGainMultiplier = 1.0,
  }) {
    return showDialog<PartyEventSpec>(
      context: context,
      barrierDismissible: true,
      builder: (_) => PartyEventDialog(
        currentBalance: currentBalance,
        actionPoints: actionPoints,
        ownsHouse: ownsHouse,
        ownsYacht: ownsYacht,
        recruitedContactsCount: recruitedContactsCount,
        activeRelationshipsCount: activeRelationshipsCount,
        radarGainMultiplier: radarGainMultiplier,
      ),
    );
  }

  bool _hasVenue(PartyEventSpec spec) {
    switch (spec.type) {
      case PartyEventType.residenceDinner:
        return ownsHouse;
      case PartyEventType.yachtVipParty:
        return ownsYacht;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF121620),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: const Color(0xFFF472B6).withValues(alpha: 0.65),
          width: 1.3,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF472B6).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.celebration_rounded,
                      color: Color(0xFFF472B6),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ÖZEL DAVET & VIP PARTİ',
                          style: TextStyle(
                            fontSize: 12.5,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFF472B6),
                          ),
                        ),
                        Text(
                          'Haftada 1 kez düzenlenebilir • Sadakat, İlgi ve Prestij kazandırır',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Katılımcı Özeti
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF171C27),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF252D3D)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _summaryPill(
                      'Bağlı Ağ Kişisi',
                      '$recruitedContactsCount kişi',
                      const Color(0xFFC084FC),
                    ),
                    Container(
                      width: 1,
                      height: 22,
                      color: const Color(0xFF252D3D),
                    ),
                    _summaryPill(
                      'Aktif İlişki',
                      '$activeRelationshipsCount kişi',
                      const Color(0xFFF472B6),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              for (int i = 0; i < PartyEventSpec.allSpecs.length; i++) ...[
                _buildOptionCard(context, PartyEventSpec.allSpecs[i]),
                if (i < PartyEventSpec.allSpecs.length - 1)
                  const SizedBox(height: 10),
              ],
              const SizedBox(height: 14),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Color(0xFF333C4F)),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(null),
                child: const Text(
                  'Vazgeç',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryPill(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 9.5, color: Colors.white54),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildOptionCard(BuildContext context, PartyEventSpec spec) {
    final hasVenue = _hasVenue(spec);
    final hasAp = actionPoints > 0;
    final canAfford = currentBalance >= spec.cost;
    final canHost = hasVenue && hasAp && canAfford;
    final effectiveRadarPct =
        (spec.radarRisk * radarGainMultiplier * 100).round();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF171C27),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: hasVenue
              ? spec.accentColor.withValues(alpha: 0.72)
              : const Color(0xFF283042),
          width: hasVenue ? 1.25 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Davet Mekânı Kapak Görseli (dosya yoksa ikonlu koyu degrade yedek)
          SizedBox(
            height: 112,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  spec.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          spec.accentColor.withValues(alpha: 0.24),
                          const Color(0xFF10141E),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        spec.icon,
                        size: 34,
                        color: spec.accentColor.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.20),
                        const Color(0xFF171C27).withValues(alpha: 0.65),
                        const Color(0xFF171C27).withValues(alpha: 0.96),
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 8,
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: spec.accentColor.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Icon(
                          spec.icon,
                          size: 17,
                          color: spec.accentColor,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              spec.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                shadows: [
                                  Shadow(color: Colors.black, blurRadius: 6),
                                ],
                              ),
                            ),
                            Text(
                              spec.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.2,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: [
                    _effectBadge(
                      'Prestij +${spec.prestigeGain} P',
                      const Color(0xFFD4AF37),
                    ),
                    _effectBadge(
                      'Ağ Sadakati +%${spec.contactLoyaltyGain.round()}',
                      const Color(0xFF4ADE80),
                    ),
                    _effectBadge(
                      'İlişki İlgisi +%${spec.relationshipAffectionGain.round()}',
                      const Color(0xFFF472B6),
                    ),
                    _effectBadge(
                      'Radar +%$effectiveRadarPct',
                      const Color(0xFFFF6B6B),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canHost
                          ? spec.accentColor
                          : const Color(0xFF252C3A),
                      foregroundColor: canHost ? Colors.black : Colors.white38,
                      disabledBackgroundColor: const Color(0xFF252C3A),
                      disabledForegroundColor: Colors.white38,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed:
                        canHost ? () => Navigator.of(context).pop(spec) : null,
                    icon: Icon(
                      hasVenue
                          ? Icons.celebration_rounded
                          : Icons.lock_outline_rounded,
                      size: 15,
                    ),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        !hasVenue
                            ? 'Gerekli: ${spec.venueRequirementLabel}'
                            : (!hasAp
                                ? 'Yetersiz Hamle Hakkı (1 AP Gerekir)'
                                : (canAfford
                                    ? 'Daveti Düzenle • 1 AP + ${MoneyFormatter.formatTl(spec.cost)}'
                                    : 'Yetersiz Bakiye (${MoneyFormatter.formatTl(spec.cost)})')),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _effectBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
