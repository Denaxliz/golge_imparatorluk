import 'dart:math';
import '../models/auction_item_model.dart';

/// Her 4 haftada bir (Hafta 4, 8, 12...) aktif olan Gölge Müzayede mantığı
/// ve yapay zekâ rakiplerin (Kuzgun Ailesi, Bozkurt Holding) teklif simülasyonu.
class AuctionService {
  const AuctionService();

  /// Müzayedenin bu hafta açık olup olmadığını döner (Hafta 4, 8, 12...).
  bool isAuctionWeek(int week) => week >= 4 && week % 4 == 0;

  /// Bir sonraki müzayede haftasına kaç hafta kaldığını döner.
  int weeksUntilNextAuction(int week) {
    if (isAuctionWeek(week)) return 0;
    final rem = week % 4;
    return 4 - rem;
  }

  /// İlgili müzayede haftasının parçasını seçer (henüz kazanılmamış parçalara öncelik verir).
  AuctionItemModel itemForWeek(
    int week, {
    required Set<String> ownedAuctionItemIds,
  }) {
    final unowned = AuctionCatalog.pool
        .where((item) => !ownedAuctionItemIds.contains(item.id))
        .toList();
    final cycleIndex = ((week ~/ 4) - 1).clamp(0, 9999);
    if (unowned.isNotEmpty) {
      return unowned[cycleIndex % unowned.length];
    }
    return AuctionCatalog.pool[cycleIndex % AuctionCatalog.pool.length];
  }

  /// Yapay zekâ rakiplerin bu parça için çıkabileceği gizli tavan bütçesini üretir.
  double rollRivalCeiling(AuctionItemModel item, Random random) {
    final multiplier = 1.25 + (random.nextDouble() * 0.55); // 1.25x - 1.80x
    return (item.startingBid * multiplier / 100).round() * 100.0;
  }

  /// Rakip isimlerinden birini döner.
  String rivalNameForRound(int round) {
    return round.isEven ? 'Kuzgun Ailesi' : 'Bozkurt Holding';
  }
}
