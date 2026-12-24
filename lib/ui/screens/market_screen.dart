import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/models/asset_model.dart';
import '../../models/market_asset_model.dart';
import '../../services/economy_cycle_service.dart';
import '../../services/localization_service.dart';
import '../../widgets/dialog_cover_banner.dart';
import '../../widgets/price_sparkline.dart';

class MarketScreen extends StatefulWidget {
  final List<AssetModel> assets;
  final double currentBalance;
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
  final VoidCallback? onOpenCharts;

  const MarketScreen({
    super.key,
    required this.assets,
    this.currentBalance = 0.0,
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
    this.onOpenCharts,
  });

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  bool _isBlackMarket = false;
  String _selectedFilter = 'Tümü';

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final wkUnit = loc.isEnglish ? 'wk' : 'hf';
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

    final filteredAssets = widget.assets
        .where((a) => MarketAssetCatalog.matchesFilter(a, _selectedFilter))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Borsa / Kara Borsa Sinematik Üst Banner (feat_blackmarket.jpg + karanlık overlay)
        DialogCoverBanner(
          imagePath: FeatureCoverAssets.blackmarket,
          badgeText: _isBlackMarket
              ? loc.t('mkt_badge_black')
              : loc.t('mkt_badge_official'),
          rightBadgeText:
              '${widget.economicCycle.localizedShortTag} • ${widget.cycleWeeksRemaining}$wkUnit',
          title: _isBlackMarket
              ? loc.t('mkt_title_black')
              : loc.t('mkt_title_official'),
          subtitle: _isBlackMarket
              ? loc.t('mkt_sub_black')
              : loc.t('mkt_sub_official'),
          accentColor: _isBlackMarket
              ? const Color(0xFFC084FC)
              : const Color(0xFFD4AF37),
          fallbackIcon: _isBlackMarket
              ? Icons.visibility_off_rounded
              : Icons.candlestick_chart_rounded,
          height: 82,
          borderRadius: BorderRadius.circular(12),
        ),
        const SizedBox(height: 7),
        // Üst Satır: Mod Seçimi (Resmi / Kara Borsa) + Tur Atla
        Row(
          children: [
            Expanded(
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(
                      loc.t('mkt_official_rate'),
                      style: const TextStyle(fontSize: 12),
                    ),
                    icon: const Icon(Icons.account_balance, size: 16),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(
                      loc.t('mkt_black_market'),
                      style: const TextStyle(fontSize: 12),
                    ),
                    icon: const Icon(Icons.visibility_off, size: 16),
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
              tooltip: loc.t('mkt_next_week_tooltip'),
              onPressed: widget.onNextTurn,
              icon: const Icon(Icons.fast_forward),
            ),
          ],
        ),
        const SizedBox(height: 7),

        // Ekonomik Dönem Rozeti & Banka / Müzayede / İhaleler / Analiz Şeridi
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
                    '${widget.economicCycle.localizedTitle} (${widget.cycleWeeksRemaining} $wkUnit)',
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
                  widget.hasActiveLoan ? loc.t('mkt_bank_debt') : loc.t('mkt_bank'),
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
                        ? loc.t('mkt_auction_open')
                        : loc.tf('mkt_auction_wait', {
                            'weeks': '${widget.weeksUntilAuction}',
                          }),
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
                  label: Text(
                    loc.t('mkt_tenders'),
                    style: const TextStyle(
                      fontSize: 9.8,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            if (widget.onOpenCharts != null)
              SizedBox(
                height: 30,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF7DD3FC),
                    backgroundColor:
                        const Color(0xFF38BDF8).withValues(alpha: 0.12),
                    side: BorderSide(
                      color: const Color(0xFF38BDF8).withValues(alpha: 0.6),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: widget.onOpenCharts,
                  icon: const Icon(Icons.analytics_rounded, size: 13),
                  label: Text(
                    loc.t('mkt_charts'),
                    style: const TextStyle(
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
        const SizedBox(height: 8),

        // Kategori Filtre Çipleri
        SizedBox(
          height: 30,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: MarketAssetCatalog.filterCategories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final cat = MarketAssetCatalog.filterCategories[index];
              final selected = _selectedFilter == cat;
              return ChoiceChip(
                label: Text(
                  loc.t('mkt_cat_$cat'),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: selected ? Colors.black : Colors.white70,
                  ),
                ),
                selected: selected,
                selectedColor: const Color(0xFFD4AF37),
                backgroundColor: const Color(0xFF141820),
                side: BorderSide(
                  color: selected
                      ? const Color(0xFFD4AF37)
                      : const Color(0xFF2A3244),
                ),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                onSelected: (_) => setState(() => _selectedFilter = cat),
              );
            },
          ),
        ),
        const SizedBox(height: 8),

        // Geniş ekranda 2 sütunlu, mobilde tek sütunlu Borsa Terminal Listesi
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 780;
              if (!isWide) {
                return ListView.builder(
                  itemCount: filteredAssets.length,
                  itemBuilder: (context, index) {
                    return _buildAssetTerminalCard(filteredAssets[index]);
                  },
                );
              }

              final pairCount = (filteredAssets.length / 2).ceil();
              return ListView.builder(
                itemCount: pairCount,
                itemBuilder: (context, rowIdx) {
                  final firstIdx = rowIdx * 2;
                  final secondIdx = firstIdx + 1;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildAssetTerminalCard(filteredAssets[firstIdx]),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: secondIdx < filteredAssets.length
                            ? _buildAssetTerminalCard(filteredAssets[secondIdx])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  );
                },
              );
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
    final loc = LocalizationService.instance;
    final isProfit = totalPnlPercent >= 0;
    final pnlColor = isProfit
        ? const Color(0xFF4ADE80)
        : const Color(0xFFFF4D4F);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                Text(
                  loc.t('mkt_portfolio_summary'),
                  style: const TextStyle(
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
              Text(
                loc.t('mkt_total_pnl'),
                style: const TextStyle(
                  fontSize: 9,
                  letterSpacing: 0.8,
                  color: Colors.white54,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              if (!hasPortfolio)
                Text(
                  loc.t('mkt_portfolio_empty'),
                  style: const TextStyle(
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
    return MarketAssetCatalog.imagePathForAsset(asset);
  }

  (IconData, Color) _fallbackVisualForAsset(AssetModel asset) {
    switch (asset.id) {
      case 'eur_100':
        return (Icons.euro_rounded, const Color(0xFF38BDF8));
      case 'shadow_coin_mkt':
        return (Icons.currency_bitcoin_rounded, const Color(0xFFC084FC));
      case 'construction_fund':
        return (Icons.apartment_rounded, const Color(0xFF4ADE80));
      case 'contraband_goods':
        return (Icons.warning_amber_rounded, const Color(0xFFFF6B6B));
      default:
        return (Icons.candlestick_chart_rounded, const Color(0xFFD4AF37));
    }
  }

  Widget _buildAssetThumbnail(AssetModel asset) {
    final imagePath = _imagePathForAsset(asset);
    final (fallbackIcon, fallbackColor) = _fallbackVisualForAsset(asset);
    final borderColor = asset.isHighRisk
        ? const Color(0xFFFF4D4F).withValues(alpha: 0.75)
        : (_isBlackMarket
            ? const Color(0xFFA855F7).withValues(alpha: 0.65)
            : const Color(0xFFD4AF37).withValues(alpha: 0.55));

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            fallbackColor.withValues(alpha: 0.25),
            const Color(0xFF10141C),
          ],
        ),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      clipBehavior: Clip.antiAlias,
      child: imagePath != null
          ? Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Icon(
                fallbackIcon,
                size: 20,
                color: fallbackColor,
              ),
            )
          : Icon(
              fallbackIcon,
              size: 20,
              color: fallbackColor,
            ),
    );
  }

  Widget _buildAssetTerminalCard(AssetModel asset) {
    final loc = LocalizationService.instance;
    final unitPrice = _isBlackMarket ? asset.blackMarketPrice : asset.currentPrice;
    final isUp = asset.changePercent >= 0;
    final hasOwned = asset.ownedQuantity >= 1;
    final ownedInt = asset.ownedQuantity.floor();
    final maxAffordable = unitPrice > 0
        ? (widget.currentBalance / unitPrice).floor().clamp(0, 50)
        : 0;
    final pnlPercent = asset.profitLossPercent(isBlackMarket: _isBlackMarket);
    final pnlAmount = asset.profitLossAmount(isBlackMarket: _isBlackMarket);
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
          color: asset.isHighRisk
              ? const Color(0xFFFF4D4F).withValues(alpha: 0.45)
              : (_isBlackMarket
                  ? const Color(0xFF6B21A8).withValues(alpha: 0.5)
                  : const Color(0xFF262C3A)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Üst Satır: Görsel + Ad/Sembol/Kategori + Son 8 Hafta Sparkline + Fiyat & % Değişim
            Row(
              children: [
                _buildAssetThumbnail(asset),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              asset.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (asset.isHighRisk) ...[
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF4D4F)
                                    .withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: const Color(0xFFFF4D4F)
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                              child: Text(
                                loc.t('mkt_risky_badge'),
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFFF6B6B),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${loc.tickerSymbolForAsset(asset.id, asset.tickerSymbol)} • ${asset.category} (${asset.unit})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.2,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                // Son 8 hafta mini çizgi grafiği (Sparkline)
                PriceSparkline(
                  prices: sparklinePrices,
                  isPositive: asset.isTrendPositive,
                  width: 64,
                  height: 28,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      MoneyFormatter.formatTl(unitPrice),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD4AF37),
                        fontSize: 12.5,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: (isUp
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFFFF4D4F))
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        '${isUp ? '▲ +' : '▼ '}%${asset.changePercent.toStringAsFixed(1)}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 9.8,
                          color: isUp
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFFF4D4F),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Elde varsa Maliyet & Anlık Kâr/Zarar (TL ve %) Satırı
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
                        loc.tf('mkt_owned_avg', {
                          'qty': '$ownedInt',
                          'avg': MoneyFormatter.formatTl(asset.averageCost),
                        }),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.2,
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
                        '${isPnlUp ? '+' : ''}${MoneyFormatter.formatTl(pnlAmount)} (${isPnlUp ? '+' : ''}%${pnlPercent.toStringAsFixed(1)})',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 9.8,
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
            const SizedBox(height: 9),

            // Hızlı Al (x1 / x5 / Maks) ve Sat (x1 / Hepsi) Buton Çubuğu
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white30,
                        side: const BorderSide(color: Color(0xFF3A4356)),
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: hasOwned
                          ? () => widget.onSell(asset, 1, _isBlackMarket)
                          : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          loc.t('mkt_sell_1'),
                          style: const TextStyle(fontSize: 10.8),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFF6B6B),
                        disabledForegroundColor: Colors.white30,
                        side: BorderSide(
                          color: hasOwned
                              ? const Color(0xFFFF4D4F).withValues(alpha: 0.65)
                              : const Color(0xFF2D3444),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: hasOwned
                          ? () => widget.onSell(asset, ownedInt, _isBlackMarket)
                          : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          loc.t('mkt_sell_all'),
                          style: const TextStyle(
                            fontSize: 10.8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => widget.onBuy(asset, 1, _isBlackMarket),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          loc.t('mkt_buy_1'),
                          style: const TextStyle(
                            fontSize: 10.8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2B3242),
                        foregroundColor: const Color(0xFFD4AF37),
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => widget.onBuy(asset, 5, _isBlackMarket),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          loc.t('mkt_buy_5'),
                          style: const TextStyle(
                            fontSize: 10.8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1D3B2A),
                        foregroundColor: const Color(0xFF4ADE80),
                        disabledBackgroundColor: const Color(0xFF1A1F2B),
                        disabledForegroundColor: Colors.white30,
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: maxAffordable >= 1
                          ? () =>
                              widget.onBuy(asset, maxAffordable, _isBlackMarket)
                          : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          maxAffordable >= 1
                              ? loc.tf('mkt_buy_max_qty', {
                                  'qty': '$maxAffordable',
                                })
                              : loc.t('mkt_buy_max'),
                          style: const TextStyle(
                            fontSize: 10.4,
                            fontWeight: FontWeight.w900,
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
