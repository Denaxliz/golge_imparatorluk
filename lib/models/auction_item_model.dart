import 'package:material_ui/material_ui.dart';

/// Gölge Müzayede'de açık artırmaya çıkan nadir parça modeli.
class AuctionItemModel {
  final String id;
  final String title;
  final String subtitle;
  final String rewardSummary;
  final double startingBid;
  final int prestigeBonus;
  final int intelFilesBonus;
  final double radarReduction;
  final bool grantsRaidDefense;
  final double weeklyPassiveIncomeBonus;
  final Color accentColor;
  final IconData icon;

  const AuctionItemModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.rewardSummary,
    required this.startingBid,
    this.prestigeBonus = 0,
    this.intelFilesBonus = 0,
    this.radarReduction = 0.0,
    this.grantsRaidDefense = false,
    this.weeklyPassiveIncomeBonus = 0.0,
    required this.accentColor,
    required this.icon,
  });
}

/// Müzayede sonucu (oyuncu kazandıysa ödül ve nihai teklif tutarını döner).
class AuctionResult {
  final bool playerWon;
  final AuctionItemModel item;
  final double finalBid;
  final String winnerName;

  const AuctionResult({
    required this.playerWon,
    required this.item,
    required this.finalBid,
    required this.winnerName,
  });
}

/// Gölge Müzayede nadir parçalar havuzu.
class AuctionCatalog {
  static const String paintingId = 'auction_painting';
  static const String agendaId = 'auction_agenda';
  static const String armoredId = 'auction_armored';
  static const String mansionShareId = 'auction_mansion_share';

  static const List<AuctionItemModel> pool = [
    AuctionItemModel(
      id: paintingId,
      title: 'Tarihi Tablo',
      subtitle: '19. yüzyıl Boğaz koleksiyonundan kayıt dışı başyapıt',
      rewardSummary: 'Prestij +60 P (Kalıcı)',
      startingBid: 4500.0,
      prestigeBonus: 60,
      accentColor: Color(0xFFD4AF37),
      icon: Icons.palette_rounded,
    ),
    AuctionItemModel(
      id: agendaId,
      title: 'Eski Bürokratın Gizli Ajandası',
      subtitle: 'Ankara kulislerindeki isimlerin şifreli telefon ve hesap defteri',
      rewardSummary: '+2 Şantaj Dosyası & Radar -%10',
      startingBid: 6000.0,
      intelFilesBonus: 2,
      radarReduction: 0.10,
      accentColor: Color(0xFFC084FC),
      icon: Icons.menu_book_rounded,
    ),
    AuctionItemModel(
      id: armoredId,
      title: 'Plakasız Zırhlı Araç',
      subtitle: 'Özel yapım takip karıştırıcılı VIP güvenlik aracı',
      rewardSummary: 'Baskın Direnci (Haftalık Radar -%2 & Sabotaj Kalkanı)',
      startingBid: 8500.0,
      grantsRaidDefense: true,
      accentColor: Color(0xFF38BDF8),
      icon: Icons.directions_car_filled_rounded,
    ),
    AuctionItemModel(
      id: mansionShareId,
      title: 'Yalı Hissesi',
      subtitle: 'Boğaz\'daki gizli konsorsiyuma ait kira getirili pay senedi',
      rewardSummary: 'Haftalık Pasif Gelir +450 TL (Kalıcı)',
      startingBid: 11000.0,
      weeklyPassiveIncomeBonus: 450.0,
      accentColor: Color(0xFF4ADE80),
      icon: Icons.villa_rounded,
    ),
  ];

  static AuctionItemModel? findById(String id) {
    for (final item in pool) {
      if (item.id == id) return item;
    }
    return null;
  }
}
