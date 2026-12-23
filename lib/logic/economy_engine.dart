import 'dart:math';
import '../data/models/asset_model.dart';
import '../services/economy_cycle_service.dart';

class EconomyEngine {
  final Random _random = Random();

  List<AssetModel> createInitialAssets() {
    return [
      AssetModel(
        id: 'gold_kg',
        name: 'Külçe Altın',
        unit: 'kg',
        category: 'Değerli Maden',
        basePrice: 3.50,
        currentPrice: 3.50,
        previousPrice: 3.50,
      ),
      AssetModel(
        id: 'gold_gr',
        name: 'Gram Altın',
        unit: 'gr',
        category: 'Değerli Maden',
        basePrice: 0.0035, // 35 Pul
        currentPrice: 0.0035,
        previousPrice: 0.0035,
      ),
      AssetModel(
        id: 'usd_100',
        name: 'ABD Doları (100\$)',
        unit: 'paket',
        category: 'Döviz',
        basePrice: 0.0040, // 40 Pul
        currentPrice: 0.0040,
        previousPrice: 0.0040,
      ),
      AssetModel(
        id: 'oil_barrel',
        name: 'Ham Petrol',
        unit: 'varil',
        category: 'Enerji',
        basePrice: 0.0030, // 30 Pul
        currentPrice: 0.0030,
        previousPrice: 0.0030,
      ),
      AssetModel(
        id: 'wheat_ton',
        name: 'Buğday',
        unit: 'ton',
        category: 'Tarım',
        basePrice: 0.0120, // 1,20 Kuruş
        currentPrice: 0.0120,
        previousPrice: 0.0120,
      ),
      AssetModel(
        id: 'local_stock',
        name: 'Bölge Holding Hissesi',
        unit: 'lot',
        category: 'Hisse',
        basePrice: 0.50, // 50 Kuruş
        currentPrice: 0.50,
        previousPrice: 0.50,
      ),
    ];
  }

  /// Her turda (haftada) fiyatları ekonomik döngüye göre günceller
  void tickPrices(
    List<AssetModel> assets, {
    EconomicCycleInfo? cycle,
  }) {
    final volatility = cycle?.volatilityMultiplier ?? 1.0;
    final safeHavenBias = cycle?.safeHavenBias ?? 0.0;

    for (final asset in assets) {
      asset.previousPrice = asset.currentPrice;

      // % -7 ile % +7 arası doğal dalgalanma (ekonomik döngü oynaklığıyla ölçekli)
      final noise = ((_random.nextDouble() * 0.14) - 0.07) * volatility;

      // Durgunlukta Altın ve ABD Doları güvenli liman olarak yukarı eğilimlidir.
      final isSafeHaven =
          asset.id == 'gold_kg' || asset.id == 'gold_gr' || asset.id == 'usd_100';
      final cycleBias = isSafeHaven ? safeHavenBias : 0.0;

      // Oyuncu baskısı zamanla yumuşar
      asset.playerDemandPressure =
          (asset.playerDemandPressure * 0.6).clamp(0.0, 0.8);

      final multiplier =
          (1.0 + noise + cycleBias + asset.playerDemandPressure).clamp(0.4, 2.5);
      asset.currentPrice = asset.basePrice * multiplier;
      asset.recordPricePoint(asset.currentPrice);
    }
  }

  /// Oyuncu alım yaptığında fiyatı yukarı iter
  void applyBuyPressure(AssetModel asset, double amountMultiplier) {
    asset.playerDemandPressure = (asset.playerDemandPressure + amountMultiplier).clamp(0.0, 0.8);
    asset.currentPrice = asset.basePrice * (1.0 + asset.playerDemandPressure);
    asset.syncLatestPricePoint(asset.currentPrice);
  }
}