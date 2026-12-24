import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/models/asset_model.dart';
import '../../services/economy_cycle_service.dart';
import '../../widgets/price_sparkline.dart';

class MarketScreen extends StatefulWidget {
  final List<AssetModel> assets;
  final EconomicCycleInfo economicCycle;
  final int cycleWeeksRemaining;
  final bool hasActiveLoan;
  final bool isAuctionOpen;
  final int weeksUntilAuction;
  final void Function(AssetModel asset, int qty, bool isBlackMarket) onBuy;
  final void Function(AssetModel asset, int qty, bool isBlackMarket) onSell;
  final VoidCallback onNextTurn;
  final VoidCallback onOpenBank;
  final VoidCallback? onOpenAuction;
  final VoidCallback? onOpenTenders;

  const MarketScreen({
    super.key,
    required this.assets,
    required this.economicCycle,
    required this.cycleWeeksRemaining,
    required this.hasActiveLoan,
    this.isAuctionOpen = false,
    this.weeksUntilAuction = 4,
    required this.onBuy,
    required this.onSell,
    required this.onNextTurn,
    required this.onOpenBank,
    this.onOpenAuction,
    this.onOpenTenders,
  });

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  bool _isBlackMarket = false;

  @override
  Widget build(BuildContext context) {
    double totalMarketValue = 0.0;
    double totalCostBasis = 0.0;
    for (final asset in widget.assets) {
      if (asset.ownedQuantity > 0) {
        final price = _isBlackMarket ? asset.blackMarketPrice : asset.currentPrice;
        totalMarketValue += asset.ownedQuantity * price;
        totalCostBasis += asset.ownedQuantity * asset.averageCost;
      }
    }
    final hasPortfolio = totalCostBasis > 0;
    final totalPnlValue = totalMarketValue - totalCostBasis;
    final totalPnlPercent =
        hasPortfolio ? (totalPnlValue / totalCostBasis) * 100 : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Üst Satır: Mod Seçimi (Resmi / Kara Borsa) + Tur Atla
        Row(
          children: [
            Expanded(
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    label: Text('Resmi Kur', style: TextStyle(fontSize: 12)),
                    icon: Icon(Icons.account_balance, size: 16),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Kara Borsa', style: TextStyle(fontSize: 12)),
                    icon: Icon(Icons.visibility_off, size: 16),
                  ),
                ],
                selected: {_isBlackMarket},
                onSelectionChanged: (set) {
                  setState(() => _isBlackMarket = set.first);
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return _isBlackMarket
                          ? const Color(0xFF4A1D4A)
                          : const Color(0xFF1E3A2F);
                    }
                    return const Color(0xFF161A22);
                  }),
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return Colors.white;
                    }
                    return Colors.white70;
                  }),
                  iconColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return _isBlackMarket
                          ? const Color(0xFFD8B4FE)
                          : const Color(0xFF4ADE80);
                    }
                    return Colors.white70;
                  }),
                  side: WidgetStateProperty.all(
                    const BorderSide(color: Color(0xFF323A4B)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
              ),
              tooltip: '1 Hafta İlerle (Fiyatları Güncelle)',
              onPressed: widget.onNextTurn,
              icon: const Icon(Icons.fast_forward),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          _isBlackMarket
              ? 'Kara Borsa: %20 pahalı ama Devlet Radarını artırmaz.'
              : 'Resmi Kur: Daha ucuz ama her alım kayda geçer (Radar +).',
          style: TextStyle(
            fontSize: 11,
            color: _isBlackMarket ? const Color(0xFFD8B4FE) : Colors.white60,
          ),
        ),
        const SizedBox(height: 8),

        // Ekonomik Dönem Rozeti & Banka / Müzayede / İhaleler Şeridi
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: widget.economicCycle.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: widget.economicCycle.color.withValues(alpha: 0.55),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.economicCycle.icon,
                    size: 13,
                    color: widget.economicCycle.color,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${widget.economicCycle.title} (${widget.cycleWeeksRemaining} hf)',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: widget.economicCycle.color,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 30,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: widget.hasActiveLoan
                      ? const Color(0xFFFF6B6B)
                      : const Color(0xFFD4AF37),
                  backgroundColor: (widget.hasActiveLoan
                          ? const Color(0xFFFF4D4F)
                          : const Color(0xFFD4AF37))
                      .withValues(alpha: 0.14),
                  side: BorderSide(
                    color: (widget.hasActiveLoan
                            ? const Color(0xFFFF4D4F)
                            : const Color(0xFFD4AF37))
                        .withValues(alpha: 0.7),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                onPressed: widget.onOpenBank,
                icon: const Icon(Icons.account_balance_rounded, size: 13),
                label: Text(
                  widget.hasActiveLoan ? 'Banka (Borç)' : 'Banka',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            if (widget.onOpenAuction != null)
              SizedBox(
                height: 30,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: widget.isAuctionOpen
                        ? Colors.black
                        : const Color(0xFFD4AF37),
                    backgroundColor: widget.isAuctionOpen
                        ? const Color(0xFFD4AF37)
                        : const Color(0xFFD4AF37).withValues(alpha: 0.12),
                    side: BorderSide(
                      color: const Color(0xFFD4AF37).withValues(
                        alpha: widget.isAuctionOpen ? 1.0 : 0.5,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: widget.onOpenAuction,
                  icon: const Icon(Icons.gavel_rounded, size: 13),
                  label: Text(
                    widget.isAuctionOpen
                        ? 'Müzayede!'
                        : 'Müzayede (${widget.weeksUntilAuction}hf)',
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            if (widget.onOpenTenders != null)
              SizedBox(
                height: 30,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF4ADE80),
                    backgroundColor:
                        const Color(0xFF4ADE80).withValues(alpha: 0.12),
                    side: BorderSide(
                      color: const Color(0xFF4ADE80).withValues(alpha: 0.65),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: widget.onOpenTenders,
                  icon: const Icon(Icons.domain_verification_rounded, size: 13),
                  label: const Text(
                    'İhaleler',
                    style: TextStyle(
                      fontSize: 9.8,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),

        // Portföy Özeti Satırı
        _buildPortfolioSummaryBar(
          totalMarketValue: totalMarketValue,
          hasPortfolio: hasPortfolio,
          totalPnlPercent: totalPnlPercent,
          totalPnlValue: totalPnlValue,
        ),
        const SizedBox(height: 10),

        // Emtia ve Yatırım Listesi
        Expanded(
          child: ListView.builder(
            itemCount: widget.assets.length,
            itemBuilder: (context, index) {
              return _buildAssetTerminalCard(widget.assets[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPortfolioSummaryBar({
    required double totalMarketValue,
    required bool hasPortfolio,
    required double totalPnlPercent,
    required double totalPnlValue,
  }) {
    final isProfit = totalPnlPercent >= 0;
    final pnlColor = isProfit
        ? const Color(0xFF4ADE80)
        : const Color(0xFFFF4D4F);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF121620),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: _isBlackMarket
              ? const Color(0xFF6B21A8).withValues(alpha: 0.55)
              : const Color(0xFF283042),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PORTFÖY ÖZETİ • TOPLAM DEĞER',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 0.9,
                    color: Colors.white54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  MoneyFormatter.formatTl(totalMarketValue),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD4AF37),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'GENEL KÂR / ZARAR',
                style: TextStyle(
                  fontSize: 9,
                  letterSpacing: 0.8,
                  color: Colors.white54,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              if (!hasPortfolio)
                const Text(
                  'Portföy Boş',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white38,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isProfit
                          ? Icons.arrow_drop_up_rounded
                          : Icons.arrow_drop_down_rounded,
                      size: 18,
                      color: pnlColor,
                    ),
                    Text(
                      '${isProfit ? '+' : ''}%${totalPnlPercent.toStringAsFixed(1)}',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: pnlColor,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '(${isProfit ? '+' : ''}${MoneyFormatter.formatTl(totalPnlValue)})',
                      style: TextStyle(
                        fontSize: 10,
                        color: pnlColor.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  String? _imagePathForAsset(AssetModel asset) {
    switch (asset.id) {
      case 'gold_kg':
      case 'gold_gr':
        return 'assets/images/market_gold.jpg';
      case 'usd_100':
        return 'assets/images/market_usd.jpg';
      case 'oil_barrel':
        return 'assets/images/market_oil.jpg';
      case 'wheat_ton':
        return 'assets/images/market_wheat.jpg';
      case 'local_stock':
        return 'assets/images/market_stock.jpg';
      default:
        return null;
    }
  }

  Widget _buildAssetThumbnail(AssetModel asset) {
    final imagePath = _imagePathForAsset(asset);
    final borderColor = _isBlackMarket
        ? const Color(0xFFA855F7).withValues(alpha: 0.65)
        : const Color(0xFFD4AF37).withValues(alpha: 0.55);

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF10141C),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      clipBehavior: Clip.antiAlias,
      child: imagePath != null
          ? Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(
                Icons.candlestick_chart_rounded,
                size: 20,
                color: Color(0xFFD4AF37),
              ),
            )
          : const Icon(
              Icons.candlestick_chart_rounded,
              size: 20,
              color: Color(0xFFD4AF37),
            ),
    );
  }

  Widget _buildAssetTerminalCard(AssetModel asset) {
    final unitPrice = _isBlackMarket ? asset.blackMarketPrice : asset.currentPrice;
    final isUp = asset.changePercent >= 0;
    final hasOwned = asset.ownedQuantity >= 1;
    final ownedInt = asset.ownedQuantity.floor();
    final pnlPercent = asset.profitLossPercent(isBlackMarket: _isBlackMarket);
    final isPnlUp = pnlPercent >= 0;
    final sparklinePrices = _isBlackMarket
        ? asset.priceHistory.map((p) => p * 1.20).toList()
        : asset.priceHistory;

    return Card(
      color: const Color(0xFF161A22),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _isBlackMarket
              ? const Color(0xFF6B21A8).withValues(alpha: 0.5)
              : const Color(0xFF262C3A),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Üst Satır: Önizleme Görseli + Ad/Kategori + Mini Grafik + Güncel TL Fiyatı
            Row(
              children: [
                _buildAssetThumbnail(asset),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${asset.name} (${asset.unit})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        asset.category,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Son 6 hafta mini çizgi grafiği (Sparkline)
                PriceSparkline(
                  prices: sparklinePrices,
                  isPositive: asset.isTrendPositive,
                  width: 62,
                  height: 26,
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      MoneyFormatter.formatTl(unitPrice),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD4AF37),
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${isUp ? '+' : ''}%${asset.changePercent.toStringAsFixed(1)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isUp
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFFFF4D4F),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Elde varsa Maliyet & Anlık Kâr/Zarar Satırı
            if (hasOwned) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF10141C),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF232B3B)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Elde: $ownedInt • Ort. Maliyet: ${MoneyFormatter.formatTl(asset.averageCost)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: (isPnlUp
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFFFF4D4F))
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${isPnlUp ? '+' : ''}%${pnlPercent.toStringAsFixed(1)}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: isPnlUp
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFFF4D4F),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),

            // Gelişmiş Al-Sat Buton Çubuğu (Overflow Korumalı)
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 34,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white38,
                        side: const BorderSide(color: Color(0xFF3A4356)),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: hasOwned
                          ? () => widget.onSell(asset, 1, _isBlackMarket)
                          : null,
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Sat (1)', style: TextStyle(fontSize: 11.5)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: SizedBox(
                    height: 34,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFF6B6B),
                        disabledForegroundColor: Colors.white38,
                        side: BorderSide(
                          color: hasOwned
                              ? const Color(0xFFFF4D4F).withValues(alpha: 0.65)
                              : const Color(0xFF2D3444),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: hasOwned
                          ? () => widget.onSell(asset, ownedInt, _isBlackMarket)
                          : null,
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Sat (Tümü)',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: SizedBox(
                    height: 34,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => widget.onBuy(asset, 1, _isBlackMarket),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Al (1)',
                          style: TextStyle(
                            fontSize: 11.5,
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
                    height: 34,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2B3242),
                        foregroundColor: const Color(0xFFD4AF37),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => widget.onBuy(asset, 10, _isBlackMarket),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Al (10)',
                          style: TextStyle(
                            fontSize: 11.5,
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
        ),
      ),
    );
  }
}
