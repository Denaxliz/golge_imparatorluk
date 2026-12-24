import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../data/models/asset_model.dart';
import '../services/localization_service.dart';

/// Üst barın altında yatay akan ve elle de kaydırılabilen Canlı Piyasa Şeridi.
/// Dolar, Euro, Altın, Gölge Coin, Liman, Tekstil ve Kuzgun Holding gibi
/// varlıkların anlık TL fiyatını ve ▲ / ▼ haftalık yüzdesel değişimini gösterir.
class MarketTickerBar extends StatefulWidget {
  final List<AssetModel> assets;
  final VoidCallback? onTapAsset;
  final VoidCallback? onTapCharts;

  const MarketTickerBar({
    super.key,
    required this.assets,
    this.onTapAsset,
    this.onTapCharts,
  });

  @override
  State<MarketTickerBar> createState() => _MarketTickerBarState();
}

class _MarketTickerBarState extends State<MarketTickerBar> {
  final ScrollController _scrollController = ScrollController();
  Timer? _autoScrollTimer;
  bool _userDragging = false;

  @override
  void initState() {
    super.initState();
    _autoScrollTimer = Timer.periodic(
      const Duration(milliseconds: 55),
      (_) => _tickScroll(),
    );
  }

  void _tickScroll() {
    if (!mounted || _userDragging || !_scrollController.hasClients) return;
    final maxExtent = _scrollController.position.maxScrollExtent;
    if (maxExtent <= 2.0) return;

    final nextOffset = _scrollController.offset + 1.05;
    if (nextOffset >= maxExtent) {
      _scrollController.jumpTo(0.0);
    } else {
      _scrollController.jumpTo(nextOffset);
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.assets.isEmpty) return const SizedBox.shrink();
    final loc = LocalizationService.instance;

    // Kesintisiz döngü hissi için varlıkları iki kez diziyoruz.
    final repeated = [...widget.assets, ...widget.assets];

    return Container(
      height: 30,
      decoration: const BoxDecoration(
        color: Color(0xFF0C1018),
        border: Border(
          bottom: BorderSide(color: Color(0xFF202736), width: 1.0),
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: widget.onTapAsset,
            child: Container(
              height: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: const BoxDecoration(
                color: Color(0xFF141B29),
                border: Border(
                  right: BorderSide(color: Color(0xFF263044), width: 1.0),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.circle,
                    size: 7,
                    color: Color(0xFF4ADE80),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    loc.t('ticker_market'),
                    style: const TextStyle(
                      fontSize: 9,
                      letterSpacing: 0.9,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollStartNotification &&
                    notification.dragDetails != null) {
                  _userDragging = true;
                } else if (notification is ScrollEndNotification) {
                  _userDragging = false;
                }
                return false;
              },
              child: ListView.separated(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: repeated.length,
                separatorBuilder: (_, _) => const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '•',
                      style: TextStyle(color: Colors.white24, fontSize: 10),
                    ),
                  ),
                ),
                itemBuilder: (context, index) {
                  final asset = repeated[index];
                  final pct = asset.changePercent;
                  final isUp = pct >= 0;
                  final color = isUp
                      ? const Color(0xFF4ADE80)
                      : const Color(0xFFFF4D4F);
                  final arrow = isUp ? '▲' : '▼';

                  return InkWell(
                    onTap: widget.onTapAsset,
                    borderRadius: BorderRadius.circular(4),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            loc.tickerSymbolForAsset(
                              asset.id,
                              asset.tickerSymbol,
                            ),
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white70,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            MoneyFormatter.formatTl(asset.currentPrice),
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 9.8,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF3E5AB),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$arrow ${isUp ? '+' : ''}${pct.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 9.2,
                              fontWeight: FontWeight.w900,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (widget.onTapCharts != null)
            InkWell(
              onTap: widget.onTapCharts,
              child: Container(
                height: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: const BoxDecoration(
                  color: Color(0xFF141B29),
                  border: Border(
                    left: BorderSide(color: Color(0xFF263044), width: 1.0),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.show_chart_rounded,
                      size: 13,
                      color: Color(0xFF38BDF8),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      loc.t('ticker_analysis'),
                      style: const TextStyle(
                        fontSize: 8.8,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF7DD3FC),
                        letterSpacing: 0.6,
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
