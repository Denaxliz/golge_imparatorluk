import 'package:material_ui/material_ui.dart';
import '../models/rival_move_model.dart';
import '../services/economy_cycle_service.dart';
import '../services/localization_service.dart';

/// Harita ekranında yer kaplamayan, tek satırlık tıklanabilir "SON DAKİKA" özet çipi.
/// Tıklandığında haftanın tüm istihbarat ve magazin manşetlerini şık bir Bottom Sheet içinde açar.
class NewsTicker extends StatelessWidget {
  final int week;
  final double radar;
  final double inflation;
  final double shadowNetwork;
  final int ownedPropertiesCount;
  final int conqueredRegionsCount;
  final RivalMoveModel? latestRivalMove;
  final EconomicCycleInfo? economicCycle;
  final String? latestTabloidHeadline;

  const NewsTicker({
    super.key,
    required this.week,
    required this.radar,
    required this.inflation,
    required this.shadowNetwork,
    required this.ownedPropertiesCount,
    required this.conqueredRegionsCount,
    this.latestRivalMove,
    this.economicCycle,
    this.latestTabloidHeadline,
  });

  List<String> _buildHeadlines() {
    final loc = LocalizationService.instance;
    final headlines = <String>[];

    const weeklyPoolTr = [
      'Merkez Bankası gece yarısı sistem kayıtlarını sessizce taramaya aldı.',
      'Kapalıçarşı kulislerinde gizemli bir alıcının altın ve döviz topladığı konuşuluyor.',
      'İstanbul iş dünyasında art arda el değiştiren mülkler dikkat çekiyor.',
      'Yerel gazeteler "görünmez sermaye" iddiasını manşete taşımaya hazırlanıyor.',
      'Bölge ticaret odaları kayıt dışı nakit akışındaki ani artışı tartışıyor.',
      'Ankara koridorlarında mali denetim ekiplerinin yeni dosya açtığı sızdı.',
      'Liman ve lojistik hatlarında gece yarısı hareketliliği yüzde 30 arttı.',
      'Ekonomi yorumcuları: "Piyasadaki büyük hamleler tek bir merkezden yönetiliyor olabilir."',
    ];

    const weeklyPoolEn = [
      'Central Bank quietly initiated a midnight audit of system logs.',
      'Grand Bazaar whispers point to a mystery buyer hoarding gold and FX.',
      'Back-to-back Istanbul property transfers draw business circles\' attention.',
      'Local press prepares a front-page story on "invisible capital."',
      'Regional chambers debate a sudden spike in off-the-books cash flow.',
      'Leaks from Ankara corridors suggest financial inspectors opened a new file.',
      'Midnight port and logistics activity surged by 30 percent.',
      'Analysts warn: "Major market moves may be coordinated from a single shadow hub."',
    ];

    final pool = loc.isEnglish ? weeklyPoolEn : weeklyPoolTr;
    final primaryIdx = (week - 1) % pool.length;
    final secondaryIdx = (week + 2) % pool.length;

    if (latestTabloidHeadline != null && latestTabloidHeadline!.isNotEmpty) {
      headlines.add(latestTabloidHeadline!);
    }
    if (latestRivalMove != null) {
      headlines.add(latestRivalMove!.tickerHeadline);
    }
    if (economicCycle != null) {
      headlines.add(
        '${economicCycle!.localizedShortTag}: ${economicCycle!.localizedEffectSummary}',
      );
    }

    headlines.add('${loc.t('hud_week_short')} $week: ${pool[primaryIdx]}');

    if (radar >= 0.70) {
      headlines.add(
        loc.isEnglish
            ? 'CRITICAL ALERT: Financial Crimes unit is closely tracking suspicious flows!'
            : 'KRİTİK UYARI: Mali Suçlar ekibi şüpheli hesap hareketlerini yakın takibe aldı!',
      );
    } else if (radar >= 0.45) {
      headlines.add(
        loc.isEnglish
            ? 'Tax inspectors started reviewing recent large property transfers.'
            : 'Vergi müfettişleri son haftalardaki büyük mülk devirlerini incelemeye başladı.',
      );
    } else {
      headlines.add(
        loc.isEnglish
            ? 'Official ledgers look clean; shadow operations remain calm.'
            : 'Resmi kayıtlarda olağan dışı bir iz yok; gölge operasyonlar sakin ilerliyor.',
      );
    }

    if (inflation >= 0.55) {
      headlines.add(
        loc.isEnglish
            ? 'Heavy buying pressure across markets: commodity prices fluctuate sharply.'
            : 'Piyasalarda yüksek alım baskısı: Emtia fiyatları sert dalgalanıyor.',
      );
    }

    if (conqueredRegionsCount > 0) {
      headlines.add(
        loc.isEnglish
            ? 'Rumors say commercial control across $conqueredRegionsCount regions belongs to one name.'
            : '$conqueredRegionsCount bölgede ticari kontrolün tek elde toplandığı iddia ediliyor.',
      );
    } else if (ownedPropertiesCount > 0) {
      headlines.add(
        loc.isEnglish
            ? '$ownedPropertiesCount strategic properties changed hands silently this quarter.'
            : 'Şehirdeki $ownedPropertiesCount stratejik mülk yeni ve gizli ortaklara devredildi.',
      );
    }

    headlines.add(pool[secondaryIdx]);
    return headlines;
  }

  void _openNewsSheet(BuildContext context, List<String> headlines, Color accent) {
    final loc = LocalizationService.instance;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF10141D),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: accent.withValues(alpha: 0.7), width: 1.1),
      ),
      builder: (sheetCtx) {
        final maxH = MediaQuery.sizeOf(sheetCtx).height * 0.72;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(top: 10, bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 10, 10),
                  child: Row(
                    children: [
                      Icon(
                        radar >= 0.65
                            ? Icons.warning_amber_rounded
                            : Icons.newspaper_rounded,
                        size: 19,
                        color: accent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.t('news_sheet_title'),
                              style: TextStyle(
                                fontSize: 12.2,
                                letterSpacing: 0.9,
                                fontWeight: FontWeight.w900,
                                color: accent,
                              ),
                            ),
                            Text(
                              loc.tf('news_sheet_sub', {'week': '$week'}),
                              style: const TextStyle(
                                fontSize: 10.2,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white60,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                const Divider(color: Color(0xFF232B3C), height: 1),
                Flexible(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
                    shrinkWrap: true,
                    itemCount: headlines.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final isLead = idx == 0;
                      return Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: isLead
                              ? accent.withValues(alpha: 0.12)
                              : const Color(0xFF151925),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isLead
                                ? accent.withValues(alpha: 0.6)
                                : const Color(0xFF262E40),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              isLead
                                  ? Icons.bolt_rounded
                                  : Icons.circle,
                              size: isLead ? 15 : 6,
                              color: isLead ? accent : Colors.white38,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                headlines[idx],
                                style: TextStyle(
                                  fontSize: isLead ? 12 : 11.2,
                                  fontWeight: isLead
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isLead ? Colors.white : Colors.white70,
                                  height: 1.38,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final headlines = _buildHeadlines();
    final leadHeadline = headlines.isNotEmpty ? headlines.first : '';
    final isHighAlert = radar >= 0.65;
    final accentColor =
        isHighAlert ? const Color(0xFFFF4D4F) : const Color(0xFFD4AF37);

    return Container(
      height: 28,
      decoration: BoxDecoration(
        color: const Color(0xFF0E131D),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.48),
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () => _openNewsSheet(context, headlines, accentColor),
          borderRadius: BorderRadius.circular(8),
          child: Row(
            children: [
              // Sol kompakt "SON DAKİKA" rozeti
              Container(
                height: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 7),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.18),
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(7),
                  ),
                  border: Border(
                    right:
                        BorderSide(color: accentColor.withValues(alpha: 0.5)),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isHighAlert
                          ? Icons.warning_amber_rounded
                          : Icons.bolt_rounded,
                      size: 12,
                      color: accentColor,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      loc.t('news_chip_badge'),
                      style: TextStyle(
                        fontSize: 8.6,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
              // Tek satırlık özet başlık
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    leadHeadline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 5),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 14,
                  color: accentColor.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
