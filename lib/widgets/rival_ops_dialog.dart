import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';

/// Kuzgun Ailesi'ne karşı düzenlenebilen haftalık karşı operasyon türleri.
enum RivalCounterOpType {
  mediaLeak,
  marketCounter,
  poachAgent,
}

class RivalCounterOpSpec {
  final RivalCounterOpType type;
  final String title;
  final String riskTag;
  final Color riskColor;
  final double cost;
  final String summary;
  final String effectBadges;
  final IconData icon;

  const RivalCounterOpSpec({
    required this.type,
    required this.title,
    required this.riskTag,
    required this.riskColor,
    required this.cost,
    required this.summary,
    required this.effectBadges,
    required this.icon,
  });

  static const List<RivalCounterOpSpec> allOps = [
    RivalCounterOpSpec(
      type: RivalCounterOpType.mediaLeak,
      title: 'Medya Sızıntısı',
      riskTag: 'DÜŞÜK RİSK',
      riskColor: Color(0xFF4ADE80),
      cost: 350.0,
      summary:
          'Kuzgun Ailesi\'nin paravan hesaplarını basına sızdırarak 2 hafta boyunca etkilerini zayıflat.',
      effectBadges: '1 AP • Rakip Baskısı ↓ (2 Hf) • Ağ +%2 • Radar +%1',
      icon: Icons.newspaper_rounded,
    ),
    RivalCounterOpSpec(
      type: RivalCounterOpType.marketCounter,
      title: 'Piyasa Karşı Hamlesi',
      riskTag: 'ORTA RİSK',
      riskColor: Color(0xFFF59E0B),
      cost: 900.0,
      summary:
          'Rakibin emtia pozisyonlarına karşı ters emir gir; anlık nakit kazancı ve piyasada fırsat indirimi yakala.',
      effectBadges: '1 AP • +1.650 TL Gelir • Emtia -%8 • Ağ +%3 • Radar +%4',
      icon: Icons.candlestick_chart_rounded,
    ),
    RivalCounterOpSpec(
      type: RivalCounterOpType.poachAgent,
      title: 'Ağdan Adam Ayartma',
      riskTag: 'YÜKSEK RİSK',
      riskColor: Color(0xFFFF4D4F),
      cost: 2200.0,
      summary:
          'Kuzgun Ailesi\'nin kilit bir yöneticisini tarafına çek; yüksek ganimet ve büyük ağ sıçraması elde et.',
      effectBadges:
          '1 AP • +3.800 TL • Ağ +%8 • Rakip ↓ (2 Hf) • Radar +%10',
      icon: Icons.psychology_alt_rounded,
    ),
  ];
}

/// "Kuzgun Ailesi • Karşı Operasyonlar" penceresi.
class RivalOpsDialog extends StatelessWidget {
  final int currentWeek;
  final int actionPoints;
  final double currentBalance;
  final bool usedThisWeek;
  final int suppressedWeeksRemaining;

  const RivalOpsDialog({
    super.key,
    required this.currentWeek,
    required this.actionPoints,
    required this.currentBalance,
    required this.usedThisWeek,
    required this.suppressedWeeksRemaining,
  });

  static Future<RivalCounterOpSpec?> show(
    BuildContext context, {
    required int currentWeek,
    required int actionPoints,
    required double currentBalance,
    required bool usedThisWeek,
    required int suppressedWeeksRemaining,
  }) {
    return showDialog<RivalCounterOpSpec>(
      context: context,
      builder: (_) => RivalOpsDialog(
        currentWeek: currentWeek,
        actionPoints: actionPoints,
        currentBalance: currentBalance,
        usedThisWeek: usedThisWeek,
        suppressedWeeksRemaining: suppressedWeeksRemaining,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF121620),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: const Color(0xFFC084FC).withValues(alpha: 0.75),
          width: 1.3,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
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
                      color: const Color(0xFFC084FC).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.visibility_rounded,
                      color: Color(0xFFC084FC),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'KUZGUN AİLESİ • KARŞI OPERASYONLAR',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFC084FC),
                          ),
                        ),
                        Text(
                          usedThisWeek
                              ? 'Bu hafta (HF $currentWeek) karşı operasyon tamamlandı'
                              : 'Haftada 1 kez • Mevcut AP: $actionPoints',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (suppressedWeeksRemaining > 0) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ADE80).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF4ADE80).withValues(alpha: 0.55),
                    ),
                  ),
                  child: Text(
                    'Kuzgun Ailesi bastırıldı! Kalan etki süresi: $suppressedWeeksRemaining hafta.',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4ADE80),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              for (int i = 0; i < RivalCounterOpSpec.allOps.length; i++) ...[
                _buildOpCard(context, RivalCounterOpSpec.allOps[i]),
                if (i < RivalCounterOpSpec.allOps.length - 1)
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
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Kapat'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOpCard(BuildContext context, RivalCounterOpSpec spec) {
    final canAfford = currentBalance >= spec.cost;
    final canExecute = !usedThisWeek && actionPoints > 0 && canAfford;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF171C27),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: spec.riskColor.withValues(alpha: canExecute ? 0.6 : 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(spec.icon, size: 17, color: spec.riskColor),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  spec.title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: spec.riskColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  spec.riskTag,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    color: spec.riskColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            spec.summary,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white70,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            spec.effectBadges,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: spec.riskColor.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 9),
          SizedBox(
            height: 32,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: canExecute
                    ? spec.riskColor
                    : const Color(0xFF252C3A),
                foregroundColor: canExecute ? Colors.black : Colors.white38,
                disabledBackgroundColor: const Color(0xFF252C3A),
                disabledForegroundColor: Colors.white38,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed:
                  canExecute ? () => Navigator.of(context).pop(spec) : null,
              child: Text(
                usedThisWeek
                    ? 'Bu Hafta Kullanıldı'
                    : (actionPoints <= 0
                        ? 'AP Yetersiz'
                        : (!canAfford
                            ? 'Yetersiz Bakiye (${MoneyFormatter.formatTl(spec.cost)})'
                            : 'BAŞLAT • ${MoneyFormatter.formatTl(spec.cost)}')),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
