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
  jewelry,
  staff,
}

/// 5. Alt Sekme: "Yaşam" (Kompakt, üst sabit Bilanço + 5 alt sekmeli yapı).
/// Alt menüler: Bağlantılar, Mülkler, Araçlar, Koleksiyon, Ekip.
class LifestyleTabScreen extends StatefulWidget {
  final int totalPrestige;
  final double currentBalance;
  final int actionPoints;
  final int currentWeek;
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
    this.currentWeek = 1,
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

class _LifestyleTabScreenState extends State<LifestyleTabScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: _LifestyleSubTab.values.length, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  _LifestyleSubTab get _activeTab =>
      _LifestyleSubTab.values[_tabController.index];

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
                      en ? 'WEEKLY BALANCE' : 'HAFTALIK BİLANÇO',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.6,
                        letterSpacing: 0.4,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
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

        // 2. YATAY KAYDIRILABİLİR KOYU NOIR ALT SEKMELER (TabBar: otomatik hizalama)
        Container(
          height: 44,
          decoration: const BoxDecoration(
            color: Color(0xFF10141F),
            border: Border(
              top: BorderSide(color: Color(0xFF202736)),
              bottom: BorderSide(color: Color(0xFF202736)),
            ),
          ),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: Colors.transparent,
            indicatorColor: _accentForTab(_activeTab),
            indicatorWeight: 2.5,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            labelPadding: const EdgeInsets.symmetric(horizontal: 12),
            onTap: (_) => AppHaptics.selection(),
            tabs: [
              _subTab(
                tab: _LifestyleSubTab.connections,
                icon: Icons.favorite_outline_rounded,
                label: en ? 'Connections' : 'Bağlantılar',
                badge: '$metCount/$totalRelCount',
                accent: const Color(0xFFE879F9),
              ),
              _subTab(
                tab: _LifestyleSubTab.properties,
                icon: Icons.villa_rounded,
                label: en ? 'Properties' : 'Mülkler',
                badge:
                    '${_ownedCountForCategory(LifestyleCategory.properties)}/${_totalCountForCategory(LifestyleCategory.properties)}',
                accent: LifestyleCategory.properties.color,
              ),
              _subTab(
                tab: _LifestyleSubTab.vehicles,
                icon: Icons.directions_car_filled_rounded,
                label: en ? 'Vehicles' : 'Araçlar',
                badge:
                    '${_ownedCountForCategory(LifestyleCategory.vehicles)}/${_totalCountForCategory(LifestyleCategory.vehicles)}',
                accent: LifestyleCategory.vehicles.color,
              ),
              _subTab(
                tab: _LifestyleSubTab.collection,
                icon: Icons.palette_rounded,
                label: en ? 'Collection' : 'Koleksiyon',
                badge:
                    '${_ownedCountForCategory(LifestyleCategory.collection)}/${_totalCountForCategory(LifestyleCategory.collection)}',
                accent: LifestyleCategory.collection.color,
              ),
              _subTab(
                tab: _LifestyleSubTab.jewelry,
                icon: Icons.diamond_rounded,
                label: en ? 'Jewelry' : 'Mücevher',
                badge: '${widget.ownedJewelryCount}',
                accent: const Color(0xFFE879F9),
              ),
              _subTab(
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

        // 3. PARMAKLA SAĞA-SOLA KAYDIRILABİLİR KATEGORİ SAYFALARI (TabBarView)
        Expanded(
          child: TabBarView(
            controller: _tabController,
            physics: const BouncingScrollPhysics(),
            children: _LifestyleSubTab.values.map((tab) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                child: _buildContentForTab(tab),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Color _accentForTab(_LifestyleSubTab tab) {
    switch (tab) {
      case _LifestyleSubTab.connections:
        return const Color(0xFFE879F9);
      case _LifestyleSubTab.properties:
        return LifestyleCategory.properties.color;
      case _LifestyleSubTab.vehicles:
        return LifestyleCategory.vehicles.color;
      case _LifestyleSubTab.collection:
        return LifestyleCategory.collection.color;
      case _LifestyleSubTab.jewelry:
        return const Color(0xFFE879F9);
      case _LifestyleSubTab.staff:
        return LifestyleCategory.staff.color;
    }
  }

  Widget _buildContentForTab(_LifestyleSubTab tab) {
    switch (tab) {
      case _LifestyleSubTab.connections:
        return LuxuryAndRelationshipsSection(
          assets: widget.luxuryAssets,
          relationships: widget.relationships,
          totalPrestige: widget.totalPrestige,
          currentBalance: widget.currentBalance,
          actionPoints: widget.actionPoints,
          currentWeek: widget.currentWeek,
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
      case _LifestyleSubTab.jewelry:
        return _buildJewelryGiftsSection();
      case _LifestyleSubTab.staff:
        return _buildCategoryZone(LifestyleCategory.staff);
    }
  }

  Widget _buildJewelryGiftsSection() {
    final en = LocalizationService.instance.isEnglish;
    final jewelryItems = widget.luxuryAssets
        .where((a) => a.categoryType == LuxuryCategory.jewelry)
        .toList();
    if (jewelryItems.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF131823),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE879F9).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.diamond_rounded,
                size: 16,
                color: Color(0xFFE879F9),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  en ? 'JEWELRY & GIFTS' : 'MÜCEVHER / TAKI',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFE879F9),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE879F9).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  en
                      ? 'Owned: ${widget.ownedJewelryCount}'
                      : 'Elde: ${widget.ownedJewelryCount}',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 9.8,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFF5D0FE),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            en
                ? 'Buy jewelry/watches here (stackable) and pick which gift to give in Connections.'
                : 'Buradan birden fazla takı satın alıp Bağlantılar sekmesinde "Hediye Ver" ile seçerek verebilirsin (İlgi +%15 / +%25 / +%35 / +%50).',
            style: const TextStyle(
              fontSize: 10.5,
              color: Colors.white60,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < jewelryItems.length; i++) ...[
            _buildJewelryCard(jewelryItems[i], en),
            if (i < jewelryItems.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildJewelryCard(LuxuryAssetModel asset, bool en) {
    final canAfford = widget.currentBalance >= asset.purchasePrice;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0E121B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: asset.isOwned
              ? const Color(0xFFE879F9).withValues(alpha: 0.6)
              : const Color(0xFF252D3D),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: Image.asset(
              asset.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: const Color(0xFF1A2030),
                child: const Icon(
                  Icons.diamond_rounded,
                  color: Color(0xFFE879F9),
                  size: 32,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          asset.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (asset.ownedCount > 0) ...[
                        const SizedBox(width: 6),
                        Text(
                          'x${asset.ownedCount}',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFE879F9),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE879F9).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      '${en ? "Affection" : "İlgi"} +%${asset.affectionBonus}',
                      style: const TextStyle(
                        fontSize: 9.2,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFF5D0FE),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 30,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: canAfford
                                  ? const Color(0xFFE879F9)
                                  : const Color(0xFF232937),
                              foregroundColor:
                                  canAfford ? Colors.black : Colors.white38,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: canAfford
                                ? () {
                                    AppHaptics.medium();
                                    widget.onBuyLuxury(asset);
                                  }
                                : null,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${en ? "Buy" : "Satın Al"} • ${MoneyFormatter.formatTl(asset.purchasePrice)}',
                                style: const TextStyle(
                                  fontSize: 10.2,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (asset.isOwned) ...[
                        const SizedBox(width: 6),
                        SizedBox(
                          height: 30,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFFF8A8A),
                              side: BorderSide(
                                color: const Color(0xFFFF6B6B)
                                    .withValues(alpha: 0.6),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              AppHaptics.light();
                              widget.onSellLuxury(asset);
                            },
                            child: Text(
                              en ? 'Sell' : 'Sat',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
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

  Widget _subTab({
    required _LifestyleSubTab tab,
    required IconData icon,
    required String label,
    required String badge,
    required Color accent,
  }) {
    final selected = _activeTab == tab;
    return Tab(
      height: 44,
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
