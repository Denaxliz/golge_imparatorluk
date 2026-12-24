import '../data/models/asset_model.dart';

/// Haftalık ekonomi geçmişini (son 10 hafta) tutan servet & net gelir anlık kaydı.
class EconomySnapshot {
  static const int maxSnapshots = 10;

  final int week;
  final double totalWealth;
  final double weeklyNetIncome;
  final double weeklyGrossIncome;
  final double weeklyExpense;

  const EconomySnapshot({
    required this.week,
    required this.totalWealth,
    required this.weeklyNetIncome,
    required this.weeklyGrossIncome,
    required this.weeklyExpense,
  });

  Map<String, dynamic> toJson() => {
        'week': week,
        'totalWealth': totalWealth,
        'weeklyNetIncome': weeklyNetIncome,
        'weeklyGrossIncome': weeklyGrossIncome,
        'weeklyExpense': weeklyExpense,
      };

  static EconomySnapshot? fromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    final week = (raw['week'] as num?)?.toInt();
    if (week == null) return null;
    return EconomySnapshot(
      week: week,
      totalWealth: (raw['totalWealth'] as num?)?.toDouble() ?? 0.0,
      weeklyNetIncome: (raw['weeklyNetIncome'] as num?)?.toDouble() ?? 0.0,
      weeklyGrossIncome: (raw['weeklyGrossIncome'] as num?)?.toDouble() ?? 0.0,
      weeklyExpense: (raw['weeklyExpense'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Genişletilmiş 10 varlıklı borsa kataloğu, kategori filtreleri ve
/// Canlı Piyasa Şeridi (Ticker Bar) öncelik listesi.
class MarketAssetCatalog {
  static const List<String> filterCategories = [
    'Tümü',
    'Döviz',
    'Değerli Maden',
    'Hisse',
    'Fon & Emtia',
    'Kripto & Risk',
  ];

  static const List<String> primaryTickerIds = [
    'usd_100',
    'eur_100',
    'gold_kg',
    'shadow_coin_mkt',
    'port_stock',
    'textile_comm',
    'kuzgun_holding',
    'construction_fund',
    'oil_barrel',
    'contraband_goods',
  ];

  static bool matchesFilter(AssetModel asset, String filter) {
    if (filter == 'Tümü') return true;
    if (filter == 'Fon & Emtia') {
      return asset.category == 'Fon' ||
          asset.category == 'Emtia' ||
          asset.category == 'Enerji' ||
          asset.category == 'Tarım';
    }
    if (filter == 'Kripto & Risk') {
      return asset.category == 'Kripto' || asset.category == 'Yüksek Risk';
    }
    return asset.category == filter;
  }

  static String? imagePathForAsset(AssetModel asset) {
    switch (asset.id) {
      case 'usd_100':
        return 'assets/images/asset_currency_forex.jpg';
      case 'eur_100':
        return 'assets/images/asset_euro.jpg';
      case 'gold_kg':
        return 'assets/images/asset_gold_bullion.jpg';
      case 'contraband_goods':
        return 'assets/images/asset_contraband_goods.jpg';
      case 'oil_barrel':
        return 'assets/images/asset_crude_oil.jpg';
      case 'shadow_coin_mkt':
        return 'assets/images/asset_crypto_mining.jpg';
      case 'textile_comm':
        return 'assets/images/asset_textile.jpg';
      case 'port_stock':
        return 'assets/images/asset_port.jpg';
      case 'kuzgun_holding':
        return 'assets/images/asset_kuzgun_holding.jpg';
      case 'construction_fund':
        return 'assets/images/asset_construction_fund.jpg';
      default:
        return null;
    }
  }

  /// İlk açılışta mini grafiklerin canlı görünmesi için 4 haftalık hafif başlangıç
  /// geçmişiyle birlikte 10 alınıp satılabilir varlık oluşturur.
  static List<AssetModel> createInitialAssets() {
    return [
      AssetModel(
        id: 'usd_100',
        name: 'ABD Doları (100\$)',
        tickerSymbol: 'DOLAR',
        unit: 'paket',
        category: 'Döviz',
        basePrice: 3600.0,
        volatilityFactor: 0.75,
        currentPrice: 3600.0,
        previousPrice: 3550.0,
        priceHistory: const [3480.0, 3520.0, 3550.0, 3600.0],
      ),
      AssetModel(
        id: 'eur_100',
        name: 'Euro (100€)',
        tickerSymbol: 'EURO',
        unit: 'paket',
        category: 'Döviz',
        basePrice: 3950.0,
        volatilityFactor: 0.80,
        currentPrice: 3950.0,
        previousPrice: 3980.0,
        priceHistory: const [3910.0, 3960.0, 3980.0, 3950.0],
      ),
      AssetModel(
        id: 'gold_kg',
        name: 'Külçe Altın',
        tickerSymbol: 'ALTIN',
        unit: 'külçe',
        category: 'Değerli Maden',
        basePrice: 12500.0,
        volatilityFactor: 0.90,
        currentPrice: 12500.0,
        previousPrice: 12180.0,
        priceHistory: const [11900.0, 12050.0, 12180.0, 12500.0],
      ),
      AssetModel(
        id: 'shadow_coin_mkt',
        name: 'Gölge Coin',
        tickerSymbol: 'GÖLGE COIN',
        unit: 'token',
        category: 'Kripto',
        basePrice: 1850.0,
        volatilityFactor: 1.85,
        currentPrice: 1850.0,
        previousPrice: 1740.0,
        priceHistory: const [1620.0, 1790.0, 1740.0, 1850.0],
      ),
      AssetModel(
        id: 'port_stock',
        name: 'Liman Hissesi',
        tickerSymbol: 'LİMAN',
        unit: 'lot',
        category: 'Hisse',
        basePrice: 2400.0,
        volatilityFactor: 1.25,
        currentPrice: 2400.0,
        previousPrice: 2330.0,
        priceHistory: const [2210.0, 2290.0, 2330.0, 2400.0],
      ),
      AssetModel(
        id: 'textile_comm',
        name: 'Tekstil Emtia',
        tickerSymbol: 'TEKSTİL',
        unit: 'balya',
        category: 'Emtia',
        basePrice: 950.0,
        volatilityFactor: 1.05,
        currentPrice: 950.0,
        previousPrice: 970.0,
        priceHistory: const [985.0, 960.0, 970.0, 950.0],
      ),
      AssetModel(
        id: 'kuzgun_holding',
        name: 'Kuzgun Holding',
        tickerSymbol: 'KUZGUN',
        unit: 'lot',
        category: 'Hisse',
        basePrice: 4800.0,
        volatilityFactor: 1.55,
        currentPrice: 4800.0,
        previousPrice: 4620.0,
        priceHistory: const [4450.0, 4590.0, 4620.0, 4800.0],
      ),
      AssetModel(
        id: 'construction_fund',
        name: 'Lojistik & İnşaat Fonu',
        tickerSymbol: 'İNŞAAT',
        unit: 'pay',
        category: 'Fon',
        basePrice: 3100.0,
        volatilityFactor: 1.15,
        currentPrice: 3100.0,
        previousPrice: 3040.0,
        priceHistory: const [2940.0, 3010.0, 3040.0, 3100.0],
      ),
      AssetModel(
        id: 'oil_barrel',
        name: 'Ham Petrol',
        tickerSymbol: 'PETROL',
        unit: 'varil',
        category: 'Enerji',
        basePrice: 2750.0,
        volatilityFactor: 1.30,
        currentPrice: 2750.0,
        previousPrice: 2810.0,
        priceHistory: const [2720.0, 2860.0, 2810.0, 2750.0],
      ),
      AssetModel(
        id: 'contraband_goods',
        name: 'Kaçak Lüks Emtia',
        tickerSymbol: 'KAÇAK',
        unit: 'kasa',
        category: 'Yüksek Risk',
        basePrice: 5400.0,
        volatilityFactor: 2.15,
        isHighRisk: true,
        currentPrice: 5400.0,
        previousPrice: 5120.0,
        priceHistory: const [4780.0, 5260.0, 5120.0, 5400.0],
      ),
    ];
  }
}
