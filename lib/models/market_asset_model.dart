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

/// Genişletilmiş 32 varlıklı borsa kataloğu, kategori filtreleri ve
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
      // Dövizler (4)
      case 'usd_100':
        return 'assets/images/market_usd.jpg';
      case 'eur_100':
        return 'assets/images/market_eur.jpg';
      case 'gbp_100':
        return 'assets/images/market_gbp.jpg';
      case 'chf_100':
        return 'assets/images/market_chf.jpg';
      // Değerli Madenler (4)
      case 'gold_kg':
        return 'assets/images/market_gold.jpg';
      case 'silver_kg':
        return 'assets/images/market_silver.jpg';
      case 'copper_ton':
        return 'assets/images/market_copper.jpg';
      case 'platinum_kg':
        return 'assets/images/market_platinum.jpg';
      // Hisseler (8)
      case 'kuzgun_holding':
        return 'assets/images/market_kuzgun_holding.jpg';
      case 'bozkurt_holding':
        return 'assets/images/market_bozkurt_holding.jpg';
      case 'elma_tech':
        return 'assets/images/market_elma_tech.jpg';
      case 'mikro_sistemler':
        return 'assets/images/market_mikro_sistemler.jpg';
      case 'astrox_aero':
        return 'assets/images/market_astrox.jpg';
      case 'volta_motor':
        return 'assets/images/market_volta_motor.jpg';
      case 'port_stock':
        return 'assets/images/market_liman_holding.jpg';
      case 'global_enerji':
        return 'assets/images/market_global_enerji.jpg';
      // Fonlar & Emtialar (8)
      case 'oil_barrel':
        return 'assets/images/market_oil.jpg';
      case 'natural_gas':
        return 'assets/images/market_gas.jpg';
      case 'electric_grid':
        return 'assets/images/market_electric.jpg';
      case 'renewable_energy':
        return 'assets/images/market_renewable.jpg';
      case 'textile_comm':
        return 'assets/images/market_textile.jpg';
      case 'construction_fund':
        return 'assets/images/market_logistics.jpg';
      case 'grain_silo_comm':
        return 'assets/images/market_grain.jpg';
      case 'chemical_fert':
        return 'assets/images/market_chemical.jpg';
      // Kripto & Kaçak Lüks (8)
      case 'shadow_coin_mkt':
        return 'assets/images/market_golge_coin.jpg';
      case 'kuzgun_token':
        return 'assets/images/market_kuzgun_token.jpg';
      case 'shadow_eth':
        return 'assets/images/market_golge_eth.jpg';
      case 'lira_coin':
        return 'assets/images/market_lira_coin.jpg';
      case 'contraband_goods':
        return 'assets/images/market_luxury.jpg';
      case 'contraband_art':
        return 'assets/images/market_art.jpg';
      case 'blackmarket_jewelry':
        return 'assets/images/market_jewelry.jpg';
      case 'antique_artifact':
        return 'assets/images/market_antique.jpg';
      default:
        return null;
    }
  }

  /// İlk açılışta mini grafiklerin canlı görünmesi için 4 haftalık hafif başlangıç
  /// geçmişiyle birlikte 32 alınıp satılabilir varlık oluşturur.
  /// Mevcut 10 eski varlık ID'si birebir korunmuştur.
  static List<AssetModel> createInitialAssets() {
    return [
      // === 1. DÖVİZLER (4) ===
      AssetModel(
        id: 'usd_100',
        name: 'Amerikan Doları (USD)',
        tickerSymbol: 'USD',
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
        name: 'Avrupa Eurosu (EUR)',
        tickerSymbol: 'EUR',
        unit: 'paket',
        category: 'Döviz',
        basePrice: 3950.0,
        volatilityFactor: 0.80,
        currentPrice: 3950.0,
        previousPrice: 3980.0,
        priceHistory: const [3910.0, 3960.0, 3980.0, 3950.0],
      ),
      AssetModel(
        id: 'gbp_100',
        name: 'Britanya Sterlini (GBP)',
        tickerSymbol: 'GBP',
        unit: 'paket',
        category: 'Döviz',
        basePrice: 4620.0,
        volatilityFactor: 0.85,
        currentPrice: 4620.0,
        previousPrice: 4580.0,
        priceHistory: const [4490.0, 4540.0, 4580.0, 4620.0],
      ),
      AssetModel(
        id: 'chf_100',
        name: 'İsviçre Frangı (CHF)',
        tickerSymbol: 'CHF',
        unit: 'paket',
        category: 'Döviz',
        basePrice: 4180.0,
        volatilityFactor: 0.70,
        currentPrice: 4180.0,
        previousPrice: 4140.0,
        priceHistory: const [4090.0, 4120.0, 4140.0, 4180.0],
      ),

      // === 2. DEĞERLİ MADENLER (4) ===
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
        id: 'silver_kg',
        name: 'Külçe Gümüş',
        tickerSymbol: 'GÜMÜŞ',
        unit: 'külçe',
        category: 'Değerli Maden',
        basePrice: 3250.0,
        volatilityFactor: 1.05,
        currentPrice: 3250.0,
        previousPrice: 3190.0,
        priceHistory: const [3080.0, 3140.0, 3190.0, 3250.0],
      ),
      AssetModel(
        id: 'copper_ton',
        name: 'Külçe Bakır',
        tickerSymbol: 'BAKIR',
        unit: 'ton',
        category: 'Değerli Maden',
        basePrice: 4400.0,
        volatilityFactor: 1.15,
        currentPrice: 4400.0,
        previousPrice: 4320.0,
        priceHistory: const [4210.0, 4280.0, 4320.0, 4400.0],
      ),
      AssetModel(
        id: 'platinum_kg',
        name: 'Platin & Paladyum',
        tickerSymbol: 'PLATİN',
        unit: 'külçe',
        category: 'Değerli Maden',
        basePrice: 14800.0,
        volatilityFactor: 1.10,
        currentPrice: 14800.0,
        previousPrice: 14550.0,
        priceHistory: const [14200.0, 14410.0, 14550.0, 14800.0],
      ),

      // === 3. HİSSELER (8) ===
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
        id: 'bozkurt_holding',
        name: 'Bozkurt Holding',
        tickerSymbol: 'BOZKURT',
        unit: 'lot',
        category: 'Hisse',
        basePrice: 5200.0,
        volatilityFactor: 1.45,
        currentPrice: 5200.0,
        previousPrice: 5090.0,
        priceHistory: const [4950.0, 5020.0, 5090.0, 5200.0],
      ),
      AssetModel(
        id: 'elma_tech',
        name: 'Elma Teknoloji (A-Tech)',
        tickerSymbol: 'ATECH',
        unit: 'lot',
        category: 'Hisse',
        basePrice: 7400.0,
        volatilityFactor: 1.60,
        currentPrice: 7400.0,
        previousPrice: 7180.0,
        priceHistory: const [6890.0, 7040.0, 7180.0, 7400.0],
      ),
      AssetModel(
        id: 'mikro_sistemler',
        name: 'Mikro Sistemler (SoftGate)',
        tickerSymbol: 'SOFTG',
        unit: 'lot',
        category: 'Hisse',
        basePrice: 6850.0,
        volatilityFactor: 1.50,
        currentPrice: 6850.0,
        previousPrice: 6720.0,
        priceHistory: const [6510.0, 6630.0, 6720.0, 6850.0],
      ),
      AssetModel(
        id: 'astrox_aero',
        name: 'AstroX Havacılık',
        tickerSymbol: 'ASTROX',
        unit: 'lot',
        category: 'Hisse',
        basePrice: 8900.0,
        volatilityFactor: 1.85,
        currentPrice: 8900.0,
        previousPrice: 8620.0,
        priceHistory: const [8150.0, 8480.0, 8620.0, 8900.0],
      ),
      AssetModel(
        id: 'volta_motor',
        name: 'Volta Motor (EV)',
        tickerSymbol: 'VOLTA',
        unit: 'lot',
        category: 'Hisse',
        basePrice: 6100.0,
        volatilityFactor: 1.75,
        currentPrice: 6100.0,
        previousPrice: 6250.0,
        priceHistory: const [5980.0, 6340.0, 6250.0, 6100.0],
      ),
      AssetModel(
        id: 'port_stock',
        name: 'Liman & Tersane Holding',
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
        id: 'global_enerji',
        name: 'Global Enerji A.Ş.',
        tickerSymbol: 'GLBEN',
        unit: 'lot',
        category: 'Hisse',
        basePrice: 4250.0,
        volatilityFactor: 1.30,
        currentPrice: 4250.0,
        previousPrice: 4180.0,
        priceHistory: const [4050.0, 4120.0, 4180.0, 4250.0],
      ),

      // === 4. FONLAR & EMTİALAR (8) ===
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
        id: 'natural_gas',
        name: 'Doğal Gaz & Boru Hattı',
        tickerSymbol: 'DOĞALGAZ',
        unit: 'ünite',
        category: 'Enerji',
        basePrice: 3150.0,
        volatilityFactor: 1.35,
        currentPrice: 3150.0,
        previousPrice: 3080.0,
        priceHistory: const [2990.0, 3040.0, 3080.0, 3150.0],
      ),
      AssetModel(
        id: 'electric_grid',
        name: 'Elektrik & Şebeke',
        tickerSymbol: 'ŞEBEKE',
        unit: 'pay',
        category: 'Enerji',
        basePrice: 2650.0,
        volatilityFactor: 1.00,
        currentPrice: 2650.0,
        previousPrice: 2610.0,
        priceHistory: const [2560.0, 2590.0, 2610.0, 2650.0],
      ),
      AssetModel(
        id: 'renewable_energy',
        name: 'Yenilenebilir Enerji',
        tickerSymbol: 'YEŞİL',
        unit: 'pay',
        category: 'Fon',
        basePrice: 3480.0,
        volatilityFactor: 1.25,
        currentPrice: 3480.0,
        previousPrice: 3390.0,
        priceHistory: const [3250.0, 3330.0, 3390.0, 3480.0],
      ),
      AssetModel(
        id: 'textile_comm',
        name: 'Tekstil & Konfeksiyon',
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
        id: 'construction_fund',
        name: 'Lojistik & Kargo',
        tickerSymbol: 'LOJİSTİK',
        unit: 'pay',
        category: 'Fon',
        basePrice: 3100.0,
        volatilityFactor: 1.15,
        currentPrice: 3100.0,
        previousPrice: 3040.0,
        priceHistory: const [2940.0, 3010.0, 3040.0, 3100.0],
      ),
      AssetModel(
        id: 'grain_silo_comm',
        name: 'Tarım & Tahıl Deposu',
        tickerSymbol: 'TAHIL',
        unit: 'ton',
        category: 'Tarım',
        basePrice: 1680.0,
        volatilityFactor: 0.95,
        currentPrice: 1680.0,
        previousPrice: 1640.0,
        priceHistory: const [1590.0, 1615.0, 1640.0, 1680.0],
      ),
      AssetModel(
        id: 'chemical_fert',
        name: 'Kimya & Gübre Sanayii',
        tickerSymbol: 'KİMYA',
        unit: 'ton',
        category: 'Emtia',
        basePrice: 2290.0,
        volatilityFactor: 1.20,
        currentPrice: 2290.0,
        previousPrice: 2330.0,
        priceHistory: const [2260.0, 2360.0, 2330.0, 2290.0],
      ),

      // === 5. KRİPTO & KAÇAK LÜKS (8) ===
      AssetModel(
        id: 'shadow_coin_mkt',
        name: 'Gölge Coin (SHDW)',
        tickerSymbol: 'SHDW',
        unit: 'token',
        category: 'Kripto',
        basePrice: 1850.0,
        volatilityFactor: 1.85,
        currentPrice: 1850.0,
        previousPrice: 1740.0,
        priceHistory: const [1620.0, 1790.0, 1740.0, 1850.0],
      ),
      AssetModel(
        id: 'kuzgun_token',
        name: 'Kuzgun Token (KZN)',
        tickerSymbol: 'KZN',
        unit: 'token',
        category: 'Kripto',
        basePrice: 2150.0,
        volatilityFactor: 2.05,
        isHighRisk: true,
        currentPrice: 2150.0,
        previousPrice: 2040.0,
        priceHistory: const [1890.0, 2110.0, 2040.0, 2150.0],
      ),
      AssetModel(
        id: 'shadow_eth',
        name: 'Gölge Ethereum (ETER)',
        tickerSymbol: 'ETER',
        unit: 'token',
        category: 'Kripto',
        basePrice: 3820.0,
        volatilityFactor: 1.95,
        currentPrice: 3820.0,
        previousPrice: 3690.0,
        priceHistory: const [3480.0, 3620.0, 3690.0, 3820.0],
      ),
      AssetModel(
        id: 'lira_coin',
        name: 'Lira Coin (LRC)',
        tickerSymbol: 'LRC',
        unit: 'token',
        category: 'Kripto',
        basePrice: 920.0,
        volatilityFactor: 1.70,
        currentPrice: 920.0,
        previousPrice: 960.0,
        priceHistory: const [990.0, 945.0, 960.0, 920.0],
      ),
      AssetModel(
        id: 'contraband_goods',
        name: 'Kaçak Lüks Mallar',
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
      AssetModel(
        id: 'contraband_art',
        name: 'Kaçak Sanat Eserleri',
        tickerSymbol: 'SANAT',
        unit: 'parça',
        category: 'Yüksek Risk',
        basePrice: 11200.0,
        volatilityFactor: 2.25,
        isHighRisk: true,
        currentPrice: 11200.0,
        previousPrice: 10650.0,
        priceHistory: const [9900.0, 10400.0, 10650.0, 11200.0],
      ),
      AssetModel(
        id: 'blackmarket_jewelry',
        name: 'Kara Borsa Mücevherat',
        tickerSymbol: 'MÜCEV',
        unit: 'set',
        category: 'Yüksek Risk',
        basePrice: 8600.0,
        volatilityFactor: 2.10,
        isHighRisk: true,
        currentPrice: 8600.0,
        previousPrice: 8300.0,
        priceHistory: const [7950.0, 8180.0, 8300.0, 8600.0],
      ),
      AssetModel(
        id: 'antique_artifact',
        name: 'Antika & Tarihi Eser',
        tickerSymbol: 'ANTİKA',
        unit: 'parça',
        category: 'Yüksek Risk',
        basePrice: 13800.0,
        volatilityFactor: 2.30,
        isHighRisk: true,
        currentPrice: 13800.0,
        previousPrice: 13150.0,
        priceHistory: const [12500.0, 12950.0, 13150.0, 13800.0],
      ),
    ];
  }
}
