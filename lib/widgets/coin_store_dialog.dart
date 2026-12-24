import 'package:material_ui/material_ui.dart';
import '../models/coin_package_model.dart';

/// Koyu & altın temalı, 2 sekmeli "GÖLGE COİN MAĞAZASI" penceresi:
/// 1) Coin Satın Al: 5 hazır paket (test onay penceresiyle anında yükler)
/// 2) Oyun İçi Bozdur: Temiz TL bakiyesi, +1 AP veya +1 Şantaj Dosyası takası
class CoinStoreDialog extends StatefulWidget {
  final int initialCoins;
  final Future<int> Function(CoinPackageModel package) onBuyPackage;
  final Future<int?> Function(CoinExchangeOffer offer) onExchangeOffer;

  const CoinStoreDialog({
    super.key,
    required this.initialCoins,
    required this.onBuyPackage,
    required this.onExchangeOffer,
  });

  static Future<void> show(
    BuildContext context, {
    required int initialCoins,
    required Future<int> Function(CoinPackageModel package) onBuyPackage,
    required Future<int?> Function(CoinExchangeOffer offer) onExchangeOffer,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => CoinStoreDialog(
        initialCoins: initialCoins,
        onBuyPackage: onBuyPackage,
        onExchangeOffer: onExchangeOffer,
      ),
    );
  }

  @override
  State<CoinStoreDialog> createState() => _CoinStoreDialogState();
}

class _CoinStoreDialogState extends State<CoinStoreDialog> {
  int _activeTab = 0; // 0: Coin Satın Al, 1: Oyun İçi Bozdur
  late int _coins;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _coins = widget.initialCoins;
  }

  Future<void> _confirmAndBuy(CoinPackageModel pkg) async {
    if (_isBusy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF131722),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: pkg.accentColor.withValues(alpha: 0.75)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Test Satın Alma Onayı',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: pkg.accentColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${pkg.title} (${CoinStoreCatalog.formatCoins(pkg.coinAmount)} Coin • ${pkg.priceLabelTr}) paketini test modunda hesabına eklemek istiyor musun?',
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Not: Yayın sürümünde bu adım Google Play Billing / in_app_purchase / Shopier ödeme ekranına bağlanacaktır.',
                  style: TextStyle(fontSize: 10, color: Colors.white38),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Color(0xFF333C4F)),
                        ),
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Vazgeç'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: pkg.accentColor,
                          foregroundColor: Colors.black,
                        ),
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text(
                          'Onayla & Ekle',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _isBusy = true);
    final updatedCoins = await widget.onBuyPackage(pkg);
    if (!mounted) return;
    setState(() {
      _coins = updatedCoins;
      _isBusy = false;
    });
  }

  Future<void> _handleExchange(CoinExchangeOffer offer) async {
    if (_isBusy || _coins < offer.coinCost) return;
    setState(() => _isBusy = true);
    final updatedCoins = await widget.onExchangeOffer(offer);
    if (!mounted) return;
    setState(() {
      if (updatedCoins != null) {
        _coins = updatedCoins;
      }
      _isBusy = false;
    });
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
        constraints: const BoxConstraints(maxWidth: 450, maxHeight: 640),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Üst Başlık ve Canlı Coin Bakiyesi
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF181C28),
                    const Color(0xFFD4AF37).withValues(alpha: 0.12),
                  ],
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.diamond_rounded,
                        size: 22,
                        color: Color(0xFF38BDF8),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GÖLGE COİN MAĞAZASI',
                              style: TextStyle(
                                fontSize: 13.5,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFD4AF37),
                              ),
                            ),
                            Text(
                              'Tüm kayıt slotlarında ortak hesap bakiyesi',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E1824),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: const Color(0xFF38BDF8)
                                .withValues(alpha: 0.75),
                          ),
                        ),
                        child: Text(
                          '💎 ${CoinStoreCatalog.formatCoins(_coins)}',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF7DD3FC),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        label: Text(
                          'Coin Satın Al',
                          style: TextStyle(fontSize: 11.5),
                        ),
                        icon: Icon(Icons.add_shopping_cart_rounded, size: 15),
                      ),
                      ButtonSegment(
                        value: 1,
                        label: Text(
                          'Oyun İçi Bozdur',
                          style: TextStyle(fontSize: 11.5),
                        ),
                        icon: Icon(Icons.currency_exchange_rounded, size: 15),
                      ),
                    ],
                    selected: {_activeTab},
                    onSelectionChanged: (set) =>
                        setState(() => _activeTab = set.first),
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((s) {
                        if (s.contains(WidgetState.selected)) {
                          return _activeTab == 0
                              ? const Color(0xFF1F2B3D)
                              : const Color(0xFF1B3325);
                        }
                        return const Color(0xFF121620);
                      }),
                      foregroundColor: WidgetStateProperty.resolveWith((s) {
                        return s.contains(WidgetState.selected)
                            ? Colors.white
                            : Colors.white60;
                      }),
                      side: WidgetStateProperty.all(
                        const BorderSide(color: Color(0xFF323A4B)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // İçerik Listesi
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(15),
                child: _activeTab == 0
                    ? _buildBuyPackagesList()
                    : _buildExchangeList(),
              ),
            ),

            // Alt Kapat Çubuğu
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 12),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Color(0xFF31394D)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Kapat',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBuyPackagesList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < CoinStoreCatalog.packages.length; i++) ...[
          _buildPackageCard(CoinStoreCatalog.packages[i]),
          if (i < CoinStoreCatalog.packages.length - 1)
            const SizedBox(height: 9),
        ],
        const SizedBox(height: 10),
        const Text(
          'Test Modu: Paketler onay penceresi sonrası hesabına anında tanımlanır. Yayın sürümünde Google Play Billing / in_app_purchase / Shopier bağlanacaktır.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 9.8, color: Colors.white38, height: 1.35),
        ),
      ],
    );
  }

  Widget _buildPackageCard(CoinPackageModel pkg) {
    final accent = pkg.accentColor;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF151924),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: pkg.badgeText != null
              ? accent.withValues(alpha: 0.78)
              : const Color(0xFF273042),
          width: pkg.badgeText != null ? 1.3 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accent.withValues(alpha: 0.55)),
            ),
            child: Icon(pkg.icon, size: 20, color: accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 3,
                  children: [
                    Text(
                      '${CoinStoreCatalog.formatCoins(pkg.coinAmount)} Coin',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    if (pkg.badgeText != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.75),
                          ),
                        ),
                        child: Text(
                          pkg.badgeText!,
                          style: TextStyle(
                            fontSize: 8.2,
                            fontWeight: FontWeight.w900,
                            color: accent,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  pkg.title,
                  style: const TextStyle(fontSize: 11, color: Colors.white60),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 34,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: _isBusy ? null : () => _confirmAndBuy(pkg),
              child: Text(
                pkg.priceLabelTr,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExchangeList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < CoinStoreCatalog.exchangeOffers.length; i++) ...[
          _buildExchangeCard(CoinStoreCatalog.exchangeOffers[i]),
          if (i < CoinStoreCatalog.exchangeOffers.length - 1)
            const SizedBox(height: 9),
        ],
      ],
    );
  }

  Widget _buildExchangeCard(CoinExchangeOffer offer) {
    final canAfford = _coins >= offer.coinCost;
    final accent = offer.accentColor;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF151924),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: canAfford
              ? accent.withValues(alpha: 0.65)
              : const Color(0xFF252D3D),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(offer.icon, size: 19, color: accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 3,
                  children: [
                    Text(
                      offer.title,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (offer.bonusBadge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          offer.bonusBadge!,
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w900,
                            color: accent,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  offer.subtitle,
                  style: const TextStyle(fontSize: 10, color: Colors.white60),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 33,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    canAfford ? accent : const Color(0xFF252C3A),
                foregroundColor: canAfford ? Colors.black : Colors.white38,
                disabledBackgroundColor: const Color(0xFF252C3A),
                disabledForegroundColor: Colors.white38,
                padding: const EdgeInsets.symmetric(horizontal: 9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed:
                  (canAfford && !_isBusy) ? () => _handleExchange(offer) : null,
              child: Text(
                '💎 ${CoinStoreCatalog.formatCoins(offer.coinCost)}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10.5,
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
