import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/tender_model.dart';

/// Büyük Kamu İhaleleri penceresi: Nakit teklifi, Siyaset Masası desteği (%20 indirim)
/// veya Şantaj Dosyası (%35 indirim & kesin onay) ile yüksek gelirli ihaleler kazanılır.
class TendersDialog extends StatelessWidget {
  final double currentBalance;
  final int actionPoints;
  final int intelFiles;
  final bool hasPoliticsWinBonus;
  final Set<String> wonTenderIds;

  const TendersDialog({
    super.key,
    required this.currentBalance,
    required this.actionPoints,
    required this.intelFiles,
    required this.hasPoliticsWinBonus,
    required this.wonTenderIds,
  });

  static Future<TenderActionSelection?> show(
    BuildContext context, {
    required double currentBalance,
    required int actionPoints,
    required int intelFiles,
    required bool hasPoliticsWinBonus,
    required Set<String> wonTenderIds,
  }) {
    return showDialog<TenderActionSelection>(
      context: context,
      barrierDismissible: true,
      builder: (_) => TendersDialog(
        currentBalance: currentBalance,
        actionPoints: actionPoints,
        intelFiles: intelFiles,
        hasPoliticsWinBonus: hasPoliticsWinBonus,
        wonTenderIds: wonTenderIds,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF10131C),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.78),
          width: 1.5,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 640),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: BoxDecoration(
                color: const Color(0xFF161B28),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_rounded,
                    size: 21,
                    color: Color(0xFFD4AF37),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BÜYÜK KAMU İHALELERİ',
                          style: TextStyle(
                            fontSize: 13,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                        Text(
                          'AP: $actionPoints (1 AP) • Siyaset: ${hasPoliticsWinBonus ? "-%20" : "Yok"} • Dosya: $intelFiles',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    for (int i = 0; i < TenderCatalog.allTenders.length; i++) ...[
                      _buildTenderCard(context, TenderCatalog.allTenders[i]),
                      if (i < TenderCatalog.allTenders.length - 1)
                        const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Color(0xFF31394D)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(null),
                child: const Text('Kapat'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTenderCard(BuildContext context, PublicTenderModel tender) {
    final isWon = wonTenderIds.contains(tender.id);
    final accent = tender.accentColor;

    final cashCost = tender.costForMethod(TenderBidMethod.cashOnly);
    final politicsCost = tender.costForMethod(TenderBidMethod.politicsBacked);
    final intelCost = tender.costForMethod(TenderBidMethod.intelBlackmail);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isWon ? const Color(0xFF13221B) : const Color(0xFF151925),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isWon
              ? const Color(0xFF4ADE80).withValues(alpha: 0.75)
              : accent.withValues(alpha: 0.55),
          width: isWon ? 1.4 : 1.0,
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
                child: Icon(tender.icon, size: 19, color: accent),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tender.title,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      tender.subtitle,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
              if (isWon)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ADE80).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFF4ADE80)),
                  ),
                  child: const Text(
                    'SENİN ✓',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF4ADE80),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 4,
            children: [
              Text(
                'Gelir: +${MoneyFormatter.formatTl(tender.weeklyPassiveIncome)}/hf',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4ADE80),
                ),
              ),
              Text(
                'Bakım: -${MoneyFormatter.formatTl(tender.weeklyMaintenance)}/hf',
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFFFF8A8A),
                ),
              ),
              Text(
                'Prestij: +${tender.prestigeBonus} P',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD4AF37),
                ),
              ),
              Text(
                'Radar: +%${(tender.radarImpact * 100).round()}',
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFFFF6B6B),
                ),
              ),
            ],
          ),
          if (!isWon) ...[
            const SizedBox(height: 9),
            SizedBox(
              height: 32,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      (actionPoints > 0 && currentBalance >= cashCost)
                          ? accent
                          : const Color(0xFF252C3A),
                  foregroundColor:
                      (actionPoints > 0 && currentBalance >= cashCost)
                          ? Colors.black
                          : Colors.white38,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: (actionPoints > 0 && currentBalance >= cashCost)
                    ? () => Navigator.of(context).pop(
                          TenderActionSelection(
                            tender: tender,
                            method: TenderBidMethod.cashOnly,
                          ),
                        )
                    : null,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    actionPoints <= 0
                        ? '1 AP Gerekir'
                        : 'Nakit Teklif (1 AP) • ${MoneyFormatter.formatTl(cashCost)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF38BDF8),
                        side: BorderSide(
                          color: (actionPoints > 0 &&
                                  hasPoliticsWinBonus &&
                                  currentBalance >= politicsCost)
                              ? const Color(0xFF38BDF8)
                              : const Color(0xFF2B3244),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      onPressed: (actionPoints > 0 &&
                              hasPoliticsWinBonus &&
                              currentBalance >= politicsCost)
                          ? () => Navigator.of(context).pop(
                                TenderActionSelection(
                                  tender: tender,
                                  method: TenderBidMethod.politicsBacked,
                                ),
                              )
                          : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          hasPoliticsWinBonus
                              ? 'Siyaset (-%20) • ${MoneyFormatter.formatTl(politicsCost)}'
                              : 'Siyaset İktidarı Gerekli',
                          style: const TextStyle(
                            fontSize: 9.8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFC084FC),
                        side: BorderSide(
                          color: (actionPoints > 0 &&
                                  intelFiles >= 1 &&
                                  currentBalance >= intelCost)
                              ? const Color(0xFFC084FC)
                              : const Color(0xFF2B3244),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      onPressed: (actionPoints > 0 &&
                              intelFiles >= 1 &&
                              currentBalance >= intelCost)
                          ? () => Navigator.of(context).pop(
                                TenderActionSelection(
                                  tender: tender,
                                  method: TenderBidMethod.intelBlackmail,
                                ),
                              )
                          : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          intelFiles >= 1
                              ? '1 Dosya (-%35) • ${MoneyFormatter.formatTl(intelCost)}'
                              : 'Şantaj Dosyası Yok',
                          style: const TextStyle(
                            fontSize: 9.8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
