import 'dart:math';
import '../data/models/asset_model.dart';
import '../models/market_asset_model.dart';
import '../services/economy_cycle_service.dart';

class EconomyEngine {
  final Random _random = Random();

  List<AssetModel> createInitialAssets() {
    return MarketAssetCatalog.createInitialAssets();
  }

  /// Her turda (haftada) fiyatları ekonomik döngüye ve varlık oynaklığına göre günceller.
  void tickPrices(
    List<AssetModel> assets, {
    EconomicCycleInfo? cycle,
  }) {
    final volatility = cycle?.volatilityMultiplier ?? 1.0;
    final safeHavenBias = cycle?.safeHavenBias ?? 0.0;

    for (final asset in assets) {
      asset.previousPrice = asset.currentPrice;

      // Varlık bazlı oynaklık katsayısı ve ekonomik döngüyle doğal dalgalanma
      final noise = ((_random.nextDouble() * 0.14) - 0.07) *
          volatility *
          asset.volatilityFactor;

      // Durgunlukta Altın, Dolar ve Euro güvenli liman olarak yukarı eğilimlidir.
      final isSafeHaven = asset.id == 'gold_kg' ||
          asset.id == 'usd_100' ||
          asset.id == 'eur_100';
      final cycleBias = isSafeHaven ? safeHavenBias : 0.0;

      // Oyuncu baskısı zamanla yumuşar
      asset.playerDemandPressure =
          (asset.playerDemandPressure * 0.6).clamp(0.0, 0.8);

      final multiplier =
          (1.0 + noise + cycleBias + asset.playerDemandPressure)
              .clamp(0.35, 2.8);
      asset.currentPrice = (asset.basePrice * multiplier).roundToDouble();
      asset.recordPricePoint(asset.currentPrice);
    }
  }

  /// Kriz veya flaş haber çıktığında piyasada kısa süreli dinamik şok uygular.
  void applyMarketShock(
    List<AssetModel> assets, {
    double intensity = 0.06,
    bool isNegative = true,
  }) {
    for (final asset in assets) {
      final isSafeHaven = asset.id == 'gold_kg' ||
          asset.id == 'usd_100' ||
          asset.id == 'eur_100';
      final direction = isSafeHaven
          ? (isNegative ? 1.0 : -0.4)
          : (isNegative ? -1.0 : 1.0);
      final delta = direction *
          intensity *
          (0.6 + _random.nextDouble() * 0.8) *
          asset.volatilityFactor.clamp(0.7, 1.8);
      asset.previousPrice = asset.currentPrice;
      asset.currentPrice = (asset.currentPrice * (1.0 + delta))
          .clamp(asset.basePrice * 0.35, asset.basePrice * 2.8)
          .roundToDouble();
      asset.syncLatestPricePoint(asset.currentPrice);
    }
  }

  /// Oyuncu alım yaptığında fiyatı kontrollü biçimde yukarı iter.
  void applyBuyPressure(AssetModel asset, double amountMultiplier) {
    asset.playerDemandPressure =
        (asset.playerDemandPressure + amountMultiplier).clamp(0.0, 0.8);
    asset.currentPrice = (asset.basePrice * (1.0 + asset.playerDemandPressure))
        .clamp(asset.basePrice * 0.35, asset.basePrice * 2.8)
        .roundToDouble();
    asset.syncLatestPricePoint(asset.currentPrice);
  }
}