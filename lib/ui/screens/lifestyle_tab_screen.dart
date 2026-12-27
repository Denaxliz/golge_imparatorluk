import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/lifestyle_items.dart';
import '../../models/luxury_asset_model.dart';
import '../../models/relationship_model.dart';
import '../../services/localization_service.dart';
import '../../widgets/lifestyle_zone_section.dart';
import '../../widgets/luxury_and_relationships_section.dart';
import '../../widgets/tactile_card.dart';

/// 5. Alt Sekme: "Yaşam" (Sadece oyun içi mekanikler).
/// Bağlantılar / İlişkiler, Genişletilmiş Yaşam Bölgesi ve Haftalık Bilanço yer alır.
/// Başarımlar, Avatar/İsim düzenleme, Kayıt/Yedekleme ve Ayarlar sol üstteki
/// "Oyuncu Profili" ekranındadır.
class LifestyleTabScreen extends StatelessWidget {
  final int totalPrestige;
  final double currentBalance;
  final int actionPoints;
  final double weeklyNetCashflow;
  final List<LuxuryAssetModel> luxuryAssets;
  final List<RelationshipModel> relationships;
  final bool ownsAnyYacht;
  final int ownedJewelryCount;
  final bool canHostParty;
  final bool partyUsedThisWeek;
  final Set<String> ownedLifestyleItemIds;
  final VoidCallback onOpenPartyDialog;
  final VoidCallback onOpenCashflow;
  final void Function(LuxuryAssetModel asset) onBuyLuxury;
  final void Function(LuxuryAssetModel asset) onSellLuxury;
  final void Function(RelationshipModel person) onStartDating;
  final void Function(
    RelationshipModel person,
    RelationshipInteractionType type,
  ) onInteractRelationship;
  final void Function(LifestyleItem item) onBuyLifestyleItem;
  final void Function(LifestyleItem item) onSellLifestyleItem;

  const LifestyleTabScreen({
    super.key,
    required this.totalPrestige,
    required this.currentBalance,
    required this.actionPoints,
    required this.weeklyNetCashflow,
    required this.luxuryAssets,
    required this.relationships,
    required this.ownsAnyYacht,
    required this.ownedJewelryCount,
    required this.canHostParty,
    required this.partyUsedThisWeek,
    required this.ownedLifestyleItemIds,
    required this.onOpenPartyDialog,
    required this.onOpenCashflow,
    required this.onBuyLuxury,
    required this.onSellLuxury,
    required this.onStartDating,
    required this.onInteractRelationship,
    required this.onBuyLifestyleItem,
    required this.onSellLifestyleItem,
  });

  @override
  Widget build(BuildContext context) {
    final en = LocalizationService.instance.isEnglish;
    final statusInfo = LuxuryAssetCatalog.statusInfoForPrestige(totalPrestige);
    final isPositive = weeklyNetCashflow >= 0;
    final netColor =
        isPositive ? const Color(0xFF4ADE80) : const Color(0xFFFF4D4F);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst Özet Başlığı & Prestij Rozeti
          Row(
            children: [
              const Icon(
                Icons.diamond_outlined,
                size: 18,
                color: Color(0xFFD4AF37),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  en ? 'LIFESTYLE & CONNECTIONS' : 'YAŞAM & BAĞLANTILAR',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.2,
                    letterSpacing: 1.2,
                    color: Color(0xFFD4AF37),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusInfo.color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: statusInfo.color.withValues(alpha: 0.65),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 12,
                        color: statusInfo.color,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '$totalPrestige P • ${statusInfo.title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.4,
                            fontWeight: FontWeight.w900,
                            color: statusInfo.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Haftalık Bilanço Hızlı Özet Kartı
          TactileCard(
            onTap: onOpenCashflow,
            borderRadius: BorderRadius.circular(13),
            splashColor: const Color(0xFFD4AF37).withValues(alpha: 0.2),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF171B26),
                    netColor.withValues(alpha: 0.12),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.55),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.receipt_long_rounded,
                      size: 19,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          en ? 'Weekly Balance Sheet' : 'Haftalık Bilanço',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          en
                              ? 'Tap to view itemized income & expenses'
                              : 'Kalem kalem gelir, gider ve net akışı gör',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 9.8,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${isPositive ? "+" : "-"}${MoneyFormatter.formatTl(weeklyNetCashflow.abs())}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12.2,
                          fontWeight: FontWeight.w900,
                          color: netColor,
                        ),
                      ),
                      Text(
                        en ? '/week' : '/hafta',
                        style: const TextStyle(
                          fontSize: 8.8,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: Color(0xFFD4AF37),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Genişletilmiş Yaşam Bölgesi (4 Kategori, Noir Görselli)
          LifestyleZoneSection(
            ownedIds: ownedLifestyleItemIds,
            currentBalance: currentBalance,
            onBuy: onBuyLifestyleItem,
            onSell: onSellLifestyleItem,
            onOpenCashflow: onOpenCashflow,
          ),
          const SizedBox(height: 12),

          // Bağlantılar / İlişkiler & Lüks Varlıklar
          LuxuryAndRelationshipsSection(
            assets: luxuryAssets,
            relationships: relationships,
            totalPrestige: totalPrestige,
            currentBalance: currentBalance,
            actionPoints: actionPoints,
            ownsAnyYacht: ownsAnyYacht,
            ownedJewelryCount: ownedJewelryCount,
            canHostParty: canHostParty,
            partyUsedThisWeek: partyUsedThisWeek,
            onOpenPartyDialog: onOpenPartyDialog,
            onBuyAsset: onBuyLuxury,
            onSellAsset: onSellLuxury,
            onStartDating: onStartDating,
            onInteractRelationship: onInteractRelationship,
          ),
        ],
      ),
    );
  }
}
