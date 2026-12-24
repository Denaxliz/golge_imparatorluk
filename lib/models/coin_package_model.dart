import 'package:material_ui/material_ui.dart';

/// Gölge Coin mağazasındaki tek bir satın alma paketi.
class CoinPackageModel {
  final String id;
  final String title;
  final int coinAmount;
  final String priceLabelTr;
  final String? badgeText;
  final Color accentColor;
  final IconData icon;

  const CoinPackageModel({
    required this.id,
    required this.title,
    required this.coinAmount,
    required this.priceLabelTr,
    this.badgeText,
    required this.accentColor,
    required this.icon,
  });
}

/// Gölge Coin'in oyun içinde bozdurulabileceği ödül türleri.
enum CoinExchangeType {
  cleanCash,
  actionPoint,
  intelFile,
}

/// Gölge Coin bozdurma / takas seçeneği.
class CoinExchangeOffer {
  final String id;
  final CoinExchangeType type;
  final String title;
  final String subtitle;
  final int coinCost;
  final double cashReward;
  final int intReward;
  final String? bonusBadge;
  final Color accentColor;
  final IconData icon;

  const CoinExchangeOffer({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.coinCost,
    this.cashReward = 0.0,
    this.intReward = 0,
    this.bonusBadge,
    required this.accentColor,
    required this.icon,
  });
}

/// Hazır Gölge Coin paketleri ve oyun içi bozdurma kataloğu.
class CoinStoreCatalog {
  static const List<CoinPackageModel> packages = [
    CoinPackageModel(
      id: 'coin_5k',
      title: 'Başlangıç Kesesi',
      coinAmount: 5000,
      priceLabelTr: '~49 TL',
      accentColor: Color(0xFF38BDF8),
      icon: Icons.diamond_outlined,
    ),
    CoinPackageModel(
      id: 'coin_10k',
      title: 'Gölge Çantası',
      coinAmount: 10000,
      priceLabelTr: '~89 TL',
      badgeText: 'EN POPÜLER',
      accentColor: Color(0xFF4ADE80),
      icon: Icons.work_outline_rounded,
    ),
    CoinPackageModel(
      id: 'coin_25k',
      title: 'Kasa Paketi',
      coinAmount: 25000,
      priceLabelTr: '~199 TL',
      accentColor: Color(0xFFC084FC),
      icon: Icons.lock_outline_rounded,
    ),
    CoinPackageModel(
      id: 'coin_50k',
      title: 'Baron Sandığı',
      coinAmount: 50000,
      priceLabelTr: '~349 TL',
      accentColor: Color(0xFFF472B6),
      icon: Icons.inventory_2_outlined,
    ),
    CoinPackageModel(
      id: 'coin_100k',
      title: 'İmparator Hazinesi',
      coinAmount: 100000,
      priceLabelTr: '~599 TL',
      badgeText: 'EN AVANTAJLI',
      accentColor: Color(0xFFD4AF37),
      icon: Icons.workspace_premium_rounded,
    ),
  ];

  static const List<CoinExchangeOffer> exchangeOffers = [
    CoinExchangeOffer(
      id: 'ex_cash_5k',
      type: CoinExchangeType.cleanCash,
      title: '5.000 TL Temiz Bakiye',
      subtitle: 'Anında temiz kasa aktarımı • Radar oluşturmaz',
      coinCost: 5000,
      cashReward: 5000.0,
      accentColor: Color(0xFF4ADE80),
      icon: Icons.payments_outlined,
    ),
    CoinExchangeOffer(
      id: 'ex_cash_25k',
      type: CoinExchangeType.cleanCash,
      title: '30.000 TL Temiz Bakiye',
      subtitle: 'Büyük yatırım fonu • +%20 ekstra TL bonusu',
      coinCost: 25000,
      cashReward: 30000.0,
      bonusBadge: '+%20 BONUS',
      accentColor: Color(0xFF4ADE80),
      icon: Icons.account_balance_wallet_outlined,
    ),
    CoinExchangeOffer(
      id: 'ex_cash_100k',
      type: CoinExchangeType.cleanCash,
      title: '140.000 TL Temiz Bakiye',
      subtitle: 'İmparatorluk sermayesi • +%40 ekstra TL bonusu',
      coinCost: 100000,
      cashReward: 140000.0,
      bonusBadge: '+%40 BONUS',
      accentColor: Color(0xFFD4AF37),
      icon: Icons.savings_outlined,
    ),
    CoinExchangeOffer(
      id: 'ex_ap_1',
      type: CoinExchangeType.actionPoint,
      title: '+1 Aksiyon Puanı (AP)',
      subtitle: 'Bu hafta için anında 1 ek hamle hakkı ekler',
      coinCost: 1500,
      intReward: 1,
      accentColor: Color(0xFF38BDF8),
      icon: Icons.bolt_rounded,
    ),
    CoinExchangeOffer(
      id: 'ex_intel_1',
      type: CoinExchangeType.intelFile,
      title: '+1 Şantaj Dosyası',
      subtitle: 'Herhangi bir krizi cezasız ve anında kapatmak için kullan',
      coinCost: 3500,
      intReward: 1,
      accentColor: Color(0xFFC084FC),
      icon: Icons.folder_special_rounded,
    ),
  ];

  /// Tam sayıları Türkçe binlik ayracıyla biçimlendirir (örn. 10000 -> "10.000").
  static String formatCoins(int amount) {
    final s = amount.abs().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buf.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write('.');
      }
    }
    return amount < 0 ? '-${buf.toString()}' : buf.toString();
  }
}
