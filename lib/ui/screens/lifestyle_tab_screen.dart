import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/lifestyle_items.dart';
import '../../models/luxury_asset_model.dart';
import '../../models/relationship_model.dart';
import '../../services/localization_service.dart';
import '../../widgets/lifestyle_zone_section.dart';
import '../../widgets/luxury_and_relationships_section.dart';
import '../../widgets/tactile_card.dart';

enum _LifestyleSubTab {
  connections,
  properties,
  vehicles,
  collection,
  staff,
}

/// 5. Alt Sekme: "Yaşam" (Kompakt, üst sabit Bilanço + 5 alt sekmeli yapı).
/// Alt menüler: Bağlantılar, Mülkler, Araçlar, Koleksiyon, Ekip.
class LifestyleTabScreen extends StatefulWidget {
  final int totalPrestige;
  final double currentBalance;
  final int actionPoints;
  final double weeklyIncome;
  final double weeklyExpense;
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
    this.weeklyIncome = 0.0,
    this.weeklyExpense = 0.0,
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
  State<LifestyleTabScreen> createState() => _LifestyleTabScreenState();
}

class _LifestyleTabScreenState extends State<LifestyleTabScreen> {
  _LifestyleSubTab _activeTab = _LifestyleSubTab.connections;

  int _ownedCountForCategory(LifestyleCategory cat) {
    return LifestyleItemsCatalog.allItems
        .where((i) =>
            i.category == cat && widget.ownedLifestyleItemIds.contains(i.id))
        .length;
  }

  int _totalCountForCategory(LifestyleCategory cat) {
    return LifestyleItemsCatalog.allItems.where((i) => i.category == cat).length;
  }

  @override
  Widget build(BuildContext context) {
    final en = LocalizationService.instance.isEnglish;
    final statusInfo =
        LuxuryAssetCatalog.statusInfoForPrestige(widget.totalPrestige);
    final isPositive = widget.weeklyNetCashflow >= 0;
    final netColor =
        isPositive ? const Color(0xFF4ADE80) : const Color(0xFFFF4D4F);
    final metCount = widget.relationships.where((r) => r.isDating).length;
    final totalRelCount = widget.relationships.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. ÜST SABİT HAFTALIK BİLANÇO ÖZET KARTI
        Container(
          margin: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF151924),
                netColor.withValues(alpha: 0.10),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.55),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.diamond_outlined,
                    size: 16,
                    color: Color(0xFFD4AF37),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      en ? 'WEEKLY BALANCE SUMMARY' : 'HAFTALIK BİLANÇO ÖZETİ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.6,
                        letterSpacing: 0.9,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: statusInfo.color.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: statusInfo.color.withValues(alpha: 0.6),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        '${widget.totalPrestige} P',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 9.2,
                          fontWeight: FontWeight.w900,
                          color: statusInfo.color,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  TactileCard(
                    onTap: widget.onOpenCashflow,
                    borderRadius: BorderRadius.circular(7),
                    splashColor:
                        const Color(0xFFD4AF37).withValues(alpha: 0.25),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.8),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.receipt_long_rounded,
                            size: 13,
                            color: Color(0xFFD4AF37),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            en ? 'Balance' : 'Bilanço',
                            style: const TextStyle(
                              fontSize: 9.8,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFF3E5AB),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _metricCell(
                      label: en ? 'Income (+)' : 'Gelir (+)',
                      value: '+${MoneyFormatter.formatTl(widget.weeklyIncome)}',
                      color: const Color(0xFF4ADE80),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _metricCell(
                      label: en ? 'Expense (-)' : 'Gider (-)',
                      value: '-${MoneyFormatter.formatTl(widget.weeklyExpense)}',
                      color: const Color(0xFFFF6B6B),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _metricCell(
                      label: en ? 'Net Flow' : 'Net Akış',
                      value:
                          '${isPositive ? "+" : "-"}${MoneyFormatter.formatTl(widget.weeklyNetCashflow.abs())}',
                      color: netColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 2. YATAY KAYDIRILABİLİR KOYU NOIR ALT SEKMELER (5 Sekme)
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _subTabPill(
                tab: _LifestyleSubTab.connections,
                icon: Icons.favorite_outline_rounded,
                label: en ? 'Connections' : 'Bağlantılar',
                badge: '$metCount/$totalRelCount',
                accent: const Color(0xFFE879F9),
              ),
              const SizedBox(width: 7),
              _subTabPill(
                tab: _LifestyleSubTab.properties,
                icon: Icons.villa_rounded,
                label: en ? 'Properties' : 'Mülkler',
                badge:
                    '${_ownedCountForCategory(LifestyleCategory.properties)}/${_totalCountForCategory(LifestyleCategory.properties)}',
                accent: LifestyleCategory.properties.color,
              ),
              const SizedBox(width: 7),
              _subTabPill(
                tab: _LifestyleSubTab.vehicles,
                icon: Icons.directions_car_filled_rounded,
                label: en ? 'Vehicles' : 'Araçlar',
                badge:
                    '${_ownedCountForCategory(LifestyleCategory.vehicles)}/${_totalCountForCategory(LifestyleCategory.vehicles)}',
                accent: LifestyleCategory.vehicles.color,
              ),
              const SizedBox(width: 7),
              _subTabPill(
                tab: _LifestyleSubTab.collection,
                icon: Icons.palette_rounded,
                label: en ? 'Collection' : 'Koleksiyon',
                badge:
                    '${_ownedCountForCategory(LifestyleCategory.collection)}/${_totalCountForCategory(LifestyleCategory.collection)}',
                accent: LifestyleCategory.collection.color,
              ),
              const SizedBox(width: 7),
              _subTabPill(
                tab: _LifestyleSubTab.staff,
                icon: Icons.shield_rounded,
                label: en ? 'Staff' : 'Ekip',
                badge:
                    '${_ownedCountForCategory(LifestyleCategory.staff)}/${_totalCountForCategory(LifestyleCategory.staff)}',
                accent: LifestyleCategory.staff.color,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // 3. SEÇİLİ ALT SEKMENİN KARTLARI
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            child: _buildActiveContent(),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveContent() {
    switch (_activeTab) {
      case _LifestyleSubTab.connections:
        return LuxuryAndRelationshipsSection(
          assets: widget.luxuryAssets,
          relationships: widget.relationships,
          totalPrestige: widget.totalPrestige,
          currentBalance: widget.currentBalance,
          actionPoints: widget.actionPoints,
          ownsAnyYacht: widget.ownsAnyYacht,
          ownedJewelryCount: widget.ownedJewelryCount,
          canHostParty: widget.canHostParty,
          partyUsedThisWeek: widget.partyUsedThisWeek,
          onlyRelationships: true,
          onOpenPartyDialog: widget.onOpenPartyDialog,
          onBuyAsset: widget.onBuyLuxury,
          onSellAsset: widget.onSellLuxury,
          onStartDating: widget.onStartDating,
          onInteractRelationship: widget.onInteractRelationship,
        );
      case _LifestyleSubTab.properties:
        return _buildCategoryZone(LifestyleCategory.properties);
      case _LifestyleSubTab.vehicles:
        return _buildCategoryZone(LifestyleCategory.vehicles);
      case _LifestyleSubTab.collection:
        return _buildCategoryZone(LifestyleCategory.collection);
      case _LifestyleSubTab.staff:
        return _buildCategoryZone(LifestyleCategory.staff);
    }
  }

  Widget _buildCategoryZone(LifestyleCategory category) {
    return LifestyleZoneSection(
      ownedIds: widget.ownedLifestyleItemIds,
      currentBalance: widget.currentBalance,
      onBuy: widget.onBuyLifestyleItem,
      onSell: widget.onSellLifestyleItem,
      onOpenCashflow: widget.onOpenCashflow,
      fixedCategory: category,
    );
  }

  Widget _subTabPill({
    required _LifestyleSubTab tab,
    required IconData icon,
    required String label,
    required String badge,
    required Color accent,
  }) {
    final selected = _activeTab == tab;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        AppHaptics.selection();
        setState(() => _activeTab = tab);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.22)
              : const Color(0xFF131722),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? accent : const Color(0xFF283042),
            width: selected ? 1.3 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: selected ? accent : Colors.white60),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.2,
                fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                color: selected ? Colors.white : Colors.white70,
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? accent.withValues(alpha: 0.28)
                    : const Color(0xFF0C1018),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 9.2,
                  fontWeight: FontWeight.w800,
                  color: selected ? accent : Colors.white54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricCell({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF0C1018),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8.6,
              color: Colors.white54,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 10.6,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
