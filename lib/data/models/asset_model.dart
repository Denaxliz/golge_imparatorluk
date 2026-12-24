class AssetModel {
  static const int maxHistoryLength = 8;

  final String id;
  final String name;
  final String tickerSymbol;
  final String unit;
  final String category; // Döviz, Değerli Maden, Hisse, Fon, Emtia, Enerji, Kripto, Yüksek Risk
  final double basePrice;
  final double volatilityFactor;
  final bool isHighRisk;
  double currentPrice;
  double previousPrice;
  double ownedQuantity;
  double averageCost;
  double playerDemandPressure; // Oyuncu alım baskısı
  List<double> priceHistory; // Son 8 haftanın fiyat geçmişi

  AssetModel({
    required this.id,
    required this.name,
    String? tickerSymbol,
    required this.unit,
    required this.category,
    required this.basePrice,
    this.volatilityFactor = 1.0,
    this.isHighRisk = false,
    required this.currentPrice,
    required this.previousPrice,
    this.ownedQuantity = 0,
    this.averageCost = 0,
    this.playerDemandPressure = 0,
    List<double>? priceHistory,
  })  : tickerSymbol = tickerSymbol ?? id.toUpperCase(),
        priceHistory = (priceHistory != null && priceHistory.isNotEmpty)
            ? List<double>.from(
                priceHistory.length > maxHistoryLength
                    ? priceHistory
                        .sublist(priceHistory.length - maxHistoryLength)
                    : priceHistory,
              )
            : <double>[currentPrice];

  /// Kara borsa fiyatı %20 daha pahalıdır ama iz bırakmaz.
  double get blackMarketPrice => currentPrice * 1.20;

  double get changePercent {
    if (previousPrice == 0) return 0;
    return ((currentPrice - previousPrice) / previousPrice) * 100;
  }

  /// Mini grafik eğilimi yükselişte (veya yatay) ise true döner.
  bool get isTrendPositive {
    if (priceHistory.length < 2) return changePercent >= 0;
    return priceHistory.last >= priceHistory.first;
  }

  /// Yeni haftalık fiyatı geçmiş listesine ekler ve son 8 haftayı tutar.
  void recordPricePoint(double price) {
    priceHistory.add(price);
    if (priceHistory.length > maxHistoryLength) {
      priceHistory =
          priceHistory.sublist(priceHistory.length - maxHistoryLength);
    }
  }

  /// Aynı hafta içindeki anlık fiyat değişimini son geçmiş noktasına yansıtır.
  void syncLatestPricePoint(double price) {
    if (priceHistory.isEmpty) {
      priceHistory.add(price);
    } else {
      priceHistory[priceHistory.length - 1] = price;
    }
  }

  /// Alım sonrası ağırlıklı ortalama maliyeti günceller.
  void recordPurchase(int qty, double unitPrice) {
    if (qty <= 0) return;
    final totalCost = (ownedQuantity * averageCost) + (qty * unitPrice);
    ownedQuantity += qty;
    averageCost = ownedQuantity > 0 ? totalCost / ownedQuantity : 0.0;
  }

  /// Satış sonrası elde kalan miktarı günceller; elde kalmazsa maliyeti sıfırlar.
  void recordSale(int qty) {
    if (qty <= 0) return;
    ownedQuantity = (ownedQuantity - qty).clamp(0.0, double.infinity);
    if (ownedQuantity <= 0.0001) {
      ownedQuantity = 0;
      averageCost = 0;
    }
  }

  /// Seçili piyasa kuruna göre anlık kâr/zarar tutarını (TL) döner.
  double profitLossAmount({required bool isBlackMarket}) {
    if (ownedQuantity <= 0 || averageCost <= 0) return 0.0;
    final marketPrice = isBlackMarket ? blackMarketPrice : currentPrice;
    return (marketPrice - averageCost) * ownedQuantity;
  }

  /// Seçili piyasa kuruna göre anlık kâr/zarar yüzdesini döner.
  double profitLossPercent({required bool isBlackMarket}) {
    if (ownedQuantity <= 0 || averageCost <= 0) return 0.0;
    final marketPrice = isBlackMarket ? blackMarketPrice : currentPrice;
    return ((marketPrice - averageCost) / averageCost) * 100;
  }
}
