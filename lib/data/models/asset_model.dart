class AssetModel {
  final String id;
  final String name;
  final String unit;
  final String category; // Değerli Maden, Döviz, Enerji, Tarım, Hisse
  final double basePrice;
  double currentPrice;
  double previousPrice;
  double ownedQuantity;
  double playerDemandPressure; // Oyuncu alım baskısı

  AssetModel({
    required this.id,
    required this.name,
    required this.unit,
    required this.category,
    required this.basePrice,
    required this.currentPrice,
    required this.previousPrice,
    this.ownedQuantity = 0,
    this.playerDemandPressure = 0,
  });

  /// Kara borsa fiyatı %20 daha pahalıdır ama iz bırakmaz
  double get blackMarketPrice => currentPrice * 1.20;

  double get changePercent {
    if (previousPrice == 0) return 0;
    return ((currentPrice - previousPrice) / previousPrice) * 100;
  }
}