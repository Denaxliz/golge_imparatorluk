import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/rival_move_model.dart';
import '../services/economy_cycle_service.dart';

/// Harita ekranında üst durum paneli ile harita arasında akan,
/// karanlık temalı ve neon vurgulu "SON DAKİKA" haber bandı.
class NewsTicker extends StatefulWidget {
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

  @override
  State<NewsTicker> createState() => _NewsTickerState();
}

class _NewsTickerState extends State<NewsTicker> {
  final ScrollController _scrollController = ScrollController();
  Timer? _scrollTimer;
  double _scrollPosition = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScrolling());
  }

  @override
  void didUpdateWidget(covariant NewsTicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.week != widget.week && _scrollController.hasClients) {
      _scrollPosition = 0.0;
      _scrollController.jumpTo(0.0);
    }
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _startScrolling() {
    _scrollTimer?.cancel();
    _scrollTimer = Timer.periodic(const Duration(milliseconds: 35), (_) {
      if (!mounted || !_scrollController.hasClients) return;
      final maxExtent = _scrollController.position.maxScrollExtent;
      if (maxExtent <= 0) return;

      _scrollPosition += 1.25;
      if (_scrollPosition >= maxExtent) {
        _scrollPosition = 0.0;
        _scrollController.jumpTo(0.0);
      } else {
        _scrollController.jumpTo(_scrollPosition);
      }
    });
  }

  List<String> _buildHeadlines() {
    final headlines = <String>[];

    // Hafta tabanlı dinamik gündem başlıkları
    const weeklyPool = [
      'Merkez Bankası gece yarısı sistem kayıtlarını sessizce taramaya aldı.',
      'Kapalıçarşı kulislerinde gizemli bir alıcının altın ve döviz topladığı konuşuluyor.',
      'İstanbul iş dünyasında art arda el değiştiren mülkler dikkat çekiyor.',
      'Yerel gazeteler "görünmez sermaye" iddiasını manşete taşımaya hazırlanıyor.',
      'Bölge ticaret odaları kayıt dışı nakit akışındaki ani artışı tartışıyor.',
      'Ankara koridorlarında mali denetim ekiplerinin yeni dosya açtığı sızdı.',
      'Liman ve lojistik hatlarında gece yarısı hareketliliği yüzde 30 arttı.',
      'Ekonomi yorumcuları: "Piyasadaki büyük hamleler tek bir merkezden yönetiliyor olabilir."',
    ];

    final primaryIdx = (widget.week - 1) % weeklyPool.length;
    final secondaryIdx = (widget.week + 2) % weeklyPool.length;

    if (widget.latestTabloidHeadline != null &&
        widget.latestTabloidHeadline!.isNotEmpty) {
      headlines.add(widget.latestTabloidHeadline!);
    }
    if (widget.latestRivalMove != null) {
      headlines.add(widget.latestRivalMove!.tickerHeadline);
    }
    if (widget.economicCycle != null) {
      headlines.add(widget.economicCycle!.tickerHeadline);
    }

    headlines.add('HF ${widget.week}: ${weeklyPool[primaryIdx]}');

    // Oyun metriklerine göre canlı istihbarat başlıkları
    if (widget.radar >= 0.70) {
      headlines.add(
        'KRİTİK UYARI: Mali Suçlar ekibi şüpheli hesap hareketlerini yakın takibe aldı!',
      );
    } else if (widget.radar >= 0.45) {
      headlines.add(
        'Vergi müfettişleri son haftalardaki büyük mülk devirlerini incelemeye başladı.',
      );
    } else {
      headlines.add(
        'Resmi kayıtlarda olağan dışı bir iz yok; gölge operasyonlar sakin ilerliyor.',
      );
    }

    if (widget.inflation >= 0.55) {
      headlines.add(
        'Piyasalarda yüksek alım baskısı: Emtia fiyatları sert dalgalanıyor.',
      );
    }

    if (widget.conqueredRegionsCount > 0) {
      headlines.add(
        '${widget.conqueredRegionsCount} bölgede ticari kontrolün tek elde toplandığı iddia ediliyor.',
      );
    } else if (widget.ownedPropertiesCount > 0) {
      headlines.add(
        'Şehirdeki ${widget.ownedPropertiesCount} stratejik mülk yeni ve gizli ortaklara devredildi.',
      );
    }

    if (widget.shadowNetwork >= 0.50) {
      headlines.add(
        'Gölge Meclisi kaynakları: Bürokrasi içindeki sessiz ağ hızla genişliyor.',
      );
    }

    headlines.add(weeklyPool[secondaryIdx]);
    return headlines;
  }

  @override
  Widget build(BuildContext context) {
    final tickerText = _buildHeadlines().join('   •   ');
    final isHighAlert = widget.radar >= 0.65;
    final accentColor = isHighAlert
        ? const Color(0xFFFF4D4F)
        : const Color(0xFFD4AF37);

    return Container(
      height: 30,
      decoration: BoxDecoration(
        color: const Color(0xFF0E131D),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.45),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.16),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          // Sol sabit "SON DAKİKA" neon rozeti
          Container(
            height: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.18),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(7),
              ),
              border: Border(
                right: BorderSide(color: accentColor.withValues(alpha: 0.5)),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isHighAlert ? Icons.warning_amber_rounded : Icons.bolt_rounded,
                  size: 13,
                  color: accentColor,
                ),
                const SizedBox(width: 4),
                Text(
                  'SON DAKİKA',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: accentColor,
                  ),
                ),
              ],
            ),
          ),
          // Sağ kayan haber metni
          Expanded(
            child: ClipRect(
              child: ListView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  Center(
                    child: Text(
                      '$tickerText   •   $tickerText',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
