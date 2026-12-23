import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/models/asset_model.dart';

class MarketScreen extends StatefulWidget {
  final List<AssetModel> assets;
  final void Function(AssetModel asset, int qty, bool isBlackMarket) onBuy;
  final void Function(AssetModel asset, int qty, bool isBlackMarket) onSell;
  final VoidCallback onNextTurn;

  const MarketScreen({
    super.key,
    required this.assets,
    required this.onBuy,
    required this.onSell,
    required this.onNextTurn,
  });

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  bool _isBlackMarket = false;

  @override
  Widget build(BuildContext context) {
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
        const SizedBox(height: 10),
        // Emtia ve Yatırım Listesi
        Expanded(
          child: ListView.builder(
            itemCount: widget.assets.length,
            itemBuilder: (context, index) {
              final asset = widget.assets[index];
              final unitPrice = _isBlackMarket ? asset.blackMarketPrice : asset.currentPrice;
              final isUp = asset.changePercent >= 0;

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
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${asset.name} (${asset.unit})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${asset.category} • Elde: ${asset.ownedQuantity.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                MoneyFormatter.format(unitPrice),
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
                                  color: isUp ? const Color(0xFF4ADE80) : const Color(0xFFE74C3C),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                disabledForegroundColor: Colors.white38,
                                side: const BorderSide(color: Color(0xFF3A4356)),
                              ),
                              onPressed: asset.ownedQuantity >= 1
                                  ? () => widget.onSell(asset, 1, _isBlackMarket)
                                  : null,
                              child: const Text('Sat (1)', style: TextStyle(fontSize: 12)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD4AF37),
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () => widget.onBuy(asset, 1, _isBlackMarket),
                              child: const Text('Al (1)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2B3242),
                                foregroundColor: const Color(0xFFD4AF37),
                              ),
                              onPressed: () => widget.onBuy(asset, 10, _isBlackMarket),
                              child: const Text('Al (10)', style: TextStyle(fontSize: 12)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}