import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../services/localization_service.dart';
import 'tactile_card.dart';

/// Kuzgun Ailesi'nin oyuncuya karşı anlık diplomatik/operasyonel tavrı.
enum KuzgunStance {
  truce,
  calm,
  tense,
  atWar,
}

/// Ağ ekranında tek bakışta okunabilen kompakt "Kuzgun Ailesi — Rakip İstihbarat" kartı.
class KuzgunIntelCard extends StatelessWidget {
  final double currentRadar;
  final int hostileMovesCount;
  final int truceWeeksRemaining;
  final int suppressedWeeksRemaining;
  final bool isRuthlessDifficulty;
  final String? latestMoveTitle;
  final double? kuzgunStockPrice;
  final double? kuzgunStockChangePercent;
  final VoidCallback onTap;

  const KuzgunIntelCard({
    super.key,
    required this.currentRadar,
    required this.hostileMovesCount,
    required this.truceWeeksRemaining,
    required this.suppressedWeeksRemaining,
    required this.isRuthlessDifficulty,
    this.latestMoveTitle,
    this.kuzgunStockPrice,
    this.kuzgunStockChangePercent,
    required this.onTap,
  });

  KuzgunStance _resolveStance() {
    if (truceWeeksRemaining > 0) return KuzgunStance.truce;
    if (currentRadar >= 0.65 ||
        (hostileMovesCount >= 4 && suppressedWeeksRemaining <= 0) ||
        (isRuthlessDifficulty && currentRadar >= 0.50)) {
      return KuzgunStance.atWar;
    }
    if (suppressedWeeksRemaining > 0 && currentRadar < 0.45) {
      return KuzgunStance.calm;
    }
    if (currentRadar >= 0.35 || hostileMovesCount >= 2 || isRuthlessDifficulty) {
      return KuzgunStance.tense;
    }
    return KuzgunStance.calm;
  }

  @override
  Widget build(BuildContext context) {
    final en = LocalizationService.instance.isEnglish;
    final stance = _resolveStance();

    final String stanceLabel;
    final Color stanceColor;
    final String adviceText;

    switch (stance) {
      case KuzgunStance.truce:
        stanceLabel = en ? 'TRUCE ($truceWeeksRemaining wk)' : 'ATEŞKES (${truceWeeksRemaining}hf)';
        stanceColor = const Color(0xFF2DD4BF);
        adviceText = en
            ? 'Truce active — expand properties and stockpile cash safely.'
            : 'Ateşkes fırsatını mülklerini büyütmek ve kasa doldurmak için kullan.';
        break;
      case KuzgunStance.calm:
        stanceLabel = en ? 'CALM' : 'SAKİN';
        stanceColor = const Color(0xFF4ADE80);
        adviceText = en
            ? 'Low rivalry pressure. Build network power before expanding aggressively.'
            : 'Rakip baskısı düşük. Büyük hamle öncesi Ağ gücünü ve yedek nakdi güçlendir.';
        break;
      case KuzgunStance.tense:
        stanceLabel = en ? 'TENSE' : 'GERGİN';
        stanceColor = const Color(0xFFF59E0B);
        adviceText = en
            ? 'Kuzgun is probing your fronts. Use Counter-Ops or hire Bodyguards.'
            : 'Kuzgun sahada yoklama yapıyor; Karşı Op veya Yakın Koruma ile önlem al.';
        break;
      case KuzgunStance.atWar:
        stanceLabel = en ? 'AT WAR' : 'SAVAŞTA';
        stanceColor = const Color(0xFFFF4D4F);
        adviceText = en
            ? 'High threat! Sign a Truce, run Sabotage, or keep Blackmail Files ready.'
            : 'Yüksek tehdit! Ateşkes imzala, Sabotaj düzenle veya Şantaj Dosyası hazır tut.';
        break;
    }

    final stockPct = kuzgunStockChangePercent ?? 0.0;
    final stockUp = stockPct >= 0;
    final stockText = kuzgunStockPrice != null
        ? 'Kuzgun Holding: ${MoneyFormatter.formatTl(kuzgunStockPrice!)} (${stockUp ? "▲+" : "▼"}${stockPct.abs().toStringAsFixed(1)}%)'
        : (en ? 'Kuzgun Holding: Monitoring' : 'Kuzgun Holding: İzleniyor');
    final moveSummary = (latestMoveTitle != null && latestMoveTitle!.isNotEmpty)
        ? latestMoveTitle!
        : (en ? 'No recent move logged' : 'Henüz doğrudan hamle yok');

    return TactileCard(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      splashColor: stanceColor.withValues(alpha: 0.22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              stanceColor.withValues(alpha: 0.13),
              const Color(0xFF131722),
            ],
          ),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: stanceColor.withValues(alpha: 0.62),
            width: 1.15,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: stanceColor.withValues(alpha: 0.75),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: Image.asset(
                      'assets/images/char_kuzgun.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: stanceColor.withValues(alpha: 0.18),
                        child: Icon(
                          Icons.visibility_rounded,
                          size: 16,
                          color: stanceColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    en
                        ? 'KUZGUN FAMILY • RIVAL INTEL'
                        : 'KUZGUN AİLESİ • RAKİP İSTİHBARAT',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.6,
                      letterSpacing: 0.7,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFF3E5AB),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: stanceColor.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: stanceColor),
                  ),
                  child: Text(
                    stanceLabel,
                    style: TextStyle(
                      fontSize: 8.8,
                      fontWeight: FontWeight.w900,
                      color: stanceColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Tek satır hisse + son hamle özeti
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$stockText • $moveSummary',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9.6,
                      fontWeight: FontWeight.w700,
                      color: stockUp
                          ? const Color(0xFF86EFAC)
                          : const Color(0xFFFCA5A5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // Kısa stratejik tavsiye / uyarı
            Text(
              adviceText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.2,
                color: Colors.white70,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
