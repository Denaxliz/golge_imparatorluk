import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/luxury_asset_model.dart';
import '../models/relationship_model.dart';

/// Profil ekranındaki "Yaşam & İlişkiler" sekmesinin tümleşik arayüzü:
/// - Üstte Prestij Unvan Rozeti, Toplam Prestij Puanı ve Özel Davet / Parti butonu
/// - Geniş ekranda sol/sağ, dar ekranda üst/alt bölünmüş:
///   1) YAŞAM & VARLIK PAZARI (gerçek görselli araba/ev/yat/mücevher kartları)
///   2) CEMİYET & İLİŞKİLER (gerçek portreli karakterler ve etkileşimler)
class LuxuryAndRelationshipsSection extends StatefulWidget {
  final List<LuxuryAssetModel> assets;
  final List<RelationshipModel> relationships;
  final int totalPrestige;
  final double currentBalance;
  final int actionPoints;
  final int currentWeek;
  final bool ownsAnyYacht;
  final int ownedJewelryCount;
  final bool canHostParty;
  final bool partyUsedThisWeek;
  final VoidCallback onOpenPartyDialog;
  final bool onlyRelationships;
  final void Function(LuxuryAssetModel asset) onBuyAsset;
  final void Function(LuxuryAssetModel asset) onSellAsset;
  final void Function(RelationshipModel person) onStartDating;
  final void Function(
    RelationshipModel person,
    RelationshipInteractionType type,
  ) onInteractRelationship;

  const LuxuryAndRelationshipsSection({
    super.key,
    required this.assets,
    required this.relationships,
    required this.totalPrestige,
    required this.currentBalance,
    required this.actionPoints,
    this.currentWeek = 1,
    required this.ownsAnyYacht,
    required this.ownedJewelryCount,
    required this.canHostParty,
    required this.partyUsedThisWeek,
    required this.onOpenPartyDialog,
    this.onlyRelationships = false,
    required this.onBuyAsset,
    required this.onSellAsset,
    required this.onStartDating,
    required this.onInteractRelationship,
  });

  @override
  State<LuxuryAndRelationshipsSection> createState() =>
      _LuxuryAndRelationshipsSectionState();
}

class _LuxuryAndRelationshipsSectionState
    extends State<LuxuryAndRelationshipsSection> {
  LuxuryCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    if (widget.onlyRelationships) {
      return _buildRelationshipsPanel();
    }
    final statusInfo =
        LuxuryAssetCatalog.statusInfoForPrestige(widget.totalPrestige);
    final statusProgress = statusInfo.progressFor(widget.totalPrestige);

    final ownedAssetsCount = widget.assets.fold<int>(
      0,
      (sum, a) => sum + a.ownedCount,
    );
    final assetUpkeep = widget.assets.fold<double>(
      0.0,
      (sum, a) => sum + a.totalWeeklyUpkeep,
    );
    final activeRelationships =
        widget.relationships.where((r) => r.isDating).toList();
    final relUpkeep = activeRelationships.fold<double>(
      0.0,
      (sum, r) => sum + r.upkeepCost,
    );
    final totalLifestyleUpkeep = assetUpkeep + relUpkeep;

    final canTapParty = widget.canHostParty &&
        !widget.partyUsedThisWeek &&
        widget.actionPoints > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. ÜST PRESTİJ UNVANI & ÖZEL DAVET KARTI
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF171B26),
                statusInfo.color.withValues(alpha: 0.10),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: statusInfo.color.withValues(alpha: 0.55),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: statusInfo.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: statusInfo.color.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Icon(
                      statusInfo.icon,
                      size: 20,
                      color: statusInfo.color,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CEMİYET STATÜSÜ & PRESTİJ',
                          style: TextStyle(
                            fontSize: 9.5,
                            letterSpacing: 1.1,
                            color: Colors.white54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          statusInfo.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: statusInfo.color,
                          ),
                        ),
                        Text(
                          statusInfo.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10131A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.65),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'PRESTİJ',
                          style: TextStyle(
                            fontSize: 8,
                            letterSpacing: 0.8,
                            color: Colors.white54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${widget.totalPrestige} P',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    statusInfo.nextThreshold != null
                        ? 'Sonraki unvan hedefi: ${statusInfo.nextThreshold} P'
                        : 'Cemiyetin Zirvesindesin!',
                    style: const TextStyle(fontSize: 10, color: Colors.white60),
                  ),
                  Text(
                    '$ownedAssetsCount Varlık • ${activeRelationships.length} İlişki • Bakım: ${MoneyFormatter.formatTl(totalLifestyleUpkeep)}/hf',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFFFF8A8A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: statusProgress,
                  minHeight: 5,
                  backgroundColor: const Color(0xFF252D3D),
                  valueColor: AlwaysStoppedAnimation<Color>(statusInfo.color),
                ),
              ),
              const SizedBox(height: 12),

              // ÖZEL DAVET / PARTİ VER BUTONU (AP + Nakit)
              SizedBox(
                height: 40,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canTapParty
                        ? const Color(0xFFF472B6)
                        : const Color(0xFF1F2533),
                    foregroundColor:
                        canTapParty ? Colors.black : Colors.white54,
                    disabledBackgroundColor: const Color(0xFF1F2533),
                    disabledForegroundColor: Colors.white54,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: canTapParty
                            ? const Color(0xFFF472B6)
                            : const Color(0xFF313A4E),
                      ),
                    ),
                  ),
                  onPressed: canTapParty ? widget.onOpenPartyDialog : null,
                  icon: Icon(
                    widget.partyUsedThisWeek
                        ? Icons.check_circle_outline_rounded
                        : (widget.canHostParty
                            ? Icons.celebration_rounded
                            : Icons.lock_outline_rounded),
                    size: 16,
                  ),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.partyUsedThisWeek
                          ? 'ÖZEL DAVET / PARTİ VER • BU HAFTA DÜZENLENDİ'
                          : (!widget.canHostParty
                              ? 'ÖZEL DAVET / PARTİ VER (EN AZ 1 EV VEYA YAT GEREKİR)'
                              : (widget.actionPoints <= 0
                                  ? 'ÖZEL DAVET / PARTİ VER (1 AP GEREKİR)'
                                  : 'ÖZEL DAVET / PARTİ VER (1 AP • HAFTADA 1)')),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. RESPONSIVE BÖLÜNMÜŞ KART YAPISI (Geniş ekranda Sol/Sağ, Mobilde Üst/Alt)
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 740;
            final marketCard = _buildLuxuryMarketPanel();
            final relationsCard = _buildRelationshipsPanel();

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: marketCard),
                  const SizedBox(width: 14),
                  Expanded(child: relationsCard),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                marketCard,
                const SizedBox(height: 14),
                relationsCard,
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildLuxuryMarketPanel() {
    final filtered = _selectedCategory == null
        ? widget.assets
        : widget.assets
            .where((a) => a.categoryType == _selectedCategory)
            .toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'YAŞAM & VARLIK PAZARI',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.1,
                  color: Color(0xFFD4AF37),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${filtered.length} Ürün',
                style: const TextStyle(fontSize: 10, color: Colors.white54),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildCategoryChip(null, 'Tümü', const Color(0xFFD4AF37)),
                const SizedBox(width: 6),
                for (final cat in LuxuryCategory.values) ...[
                  _buildCategoryChip(cat, cat.labelTr, cat.color),
                  if (cat != LuxuryCategory.values.last)
                    const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < filtered.length; i++) ...[
            _buildLuxuryAssetCard(filtered[i]),
            if (i < filtered.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryChip(
    LuxuryCategory? category,
    String label,
    Color color,
  ) {
    final isSelected = _selectedCategory == category;
    return FilterChip(
      selected: isSelected,
      showCheckmark: false,
      label: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? Colors.white : Colors.white70,
        ),
      ),
      backgroundColor: const Color(0xFF10131A),
      selectedColor: color.withValues(alpha: 0.22),
      side: BorderSide(
        color: isSelected ? color : const Color(0xFF2A3142),
        width: isSelected ? 1.3 : 1.0,
      ),
      visualDensity: VisualDensity.compact,
      onSelected: (_) => setState(() => _selectedCategory = category),
    );
  }

  Widget _buildLuxuryAssetCard(LuxuryAssetModel asset) {
    final catColor = asset.categoryType.color;
    final canAfford = widget.currentBalance >= asset.purchasePrice;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF10131A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: asset.isOwned
              ? catColor.withValues(alpha: 0.8)
              : const Color(0xFF252D3D),
          width: asset.isOwned ? 1.4 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst Görsel + Kategori & Sahiplik Rozetleri
          SizedBox(
            height: 112,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  asset.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: catColor.withValues(alpha: 0.15),
                    child: Icon(
                      asset.categoryType.icon,
                      size: 36,
                      color: catColor,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.25),
                        Colors.black.withValues(alpha: 0.78),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: catColor.withValues(alpha: 0.7)),
                    ),
                    child: Text(
                      asset.category.toUpperCase(),
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        color: catColor,
                      ),
                    ),
                  ),
                ),
                if (asset.isOwned)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0E2517).withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF4ADE80)),
                      ),
                      child: Text(
                        asset.allowMultiple
                            ? 'ELDE: ${asset.ownedCount}'
                            : 'SENİN',
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF4ADE80),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        asset.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        asset.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Etki Rozetleri ve Al / Sat Butonları
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: [
                    _miniTag(
                      'Prestij +${asset.prestigeBonus}',
                      const Color(0xFFD4AF37),
                    ),
                    _miniTag(
                      asset.upkeepCost > 0
                          ? 'Bakım ${MoneyFormatter.formatTl(asset.upkeepCost)}/hf'
                          : 'Bakım 0 TL',
                      const Color(0xFF94A3B8),
                    ),
                    _miniTag(
                      'Radar +%${(asset.radarImpact * 100).round()}',
                      const Color(0xFFFF6B6B),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    if (asset.isOwned) ...[
                      Expanded(
                        child: SizedBox(
                          height: 32,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF4ADE80),
                              side: BorderSide(
                                color: const Color(0xFF4ADE80)
                                    .withValues(alpha: 0.7),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () => widget.onSellAsset(asset),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Sat • ${MoneyFormatter.formatTl(asset.sellPrice)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (asset.canBuyMore) const SizedBox(width: 8),
                    ],
                    if (asset.canBuyMore)
                      Expanded(
                        child: SizedBox(
                          height: 32,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: canAfford
                                  ? const Color(0xFFD4AF37)
                                  : const Color(0xFF252C3A),
                              foregroundColor:
                                  canAfford ? Colors.black : Colors.white38,
                              disabledBackgroundColor: const Color(0xFF252C3A),
                              disabledForegroundColor: Colors.white38,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: canAfford
                                ? () => widget.onBuyAsset(asset)
                                : null,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Al • ${MoneyFormatter.formatTl(asset.purchasePrice)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRelationshipsPanel() {
    final activeCount = widget.relationships.where((r) => r.isDating).length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFF472B6).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'CEMİYET & İLİŞKİLER',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.1,
                  color: Color(0xFFF472B6),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Aktif: $activeCount / ${widget.relationships.length}',
                style: const TextStyle(
                  fontSize: 10.5,
                  color: Colors.white60,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Aktif ilişkiler Prestij kazandırır; ihmal edilen ilişkiler haftada -3 düşer ve %20 altında ihbar krizi doğurabilir.',
            style: TextStyle(fontSize: 10.5, color: Colors.white54, height: 1.35),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < widget.relationships.length; i++) ...[
            _buildRelationshipCard(widget.relationships[i]),
            if (i < widget.relationships.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildRelationshipCard(RelationshipModel person) {
    final accent = person.accentColor;
    final canStart = widget.currentBalance >= RelationshipModel.startDatingCost;
    final isDanger = person.isNeglectedWarning;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: isDanger ? const Color(0xFF22131A) : const Color(0xFF10131A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDanger
              ? const Color(0xFFFF4D4F)
              : (person.isPerkActive
                  ? const Color(0xFF4ADE80)
                  : (person.isDating
                      ? accent.withValues(alpha: 0.72)
                      : const Color(0xFF252D3D))),
          width: person.isDating ? 1.3 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gerçek Portre Görseli
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.8),
                    width: 1.4,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  person.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: accent.withValues(alpha: 0.16),
                    child: Icon(person.icon, size: 26, color: accent),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            person.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            person.title.toUpperCase(),
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _miniTag(
                          'Prestij +${person.prestigeBonus}',
                          const Color(0xFFD4AF37),
                        ),
                        _miniTag(
                          'Bakım ${MoneyFormatter.formatTl(person.upkeepCost)}/hf',
                          const Color(0xFFFF8A8A),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            person.description,
            style: const TextStyle(
              fontSize: 10.5,
              color: Colors.white70,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: (person.isPerkActive
                      ? const Color(0xFF4ADE80)
                      : const Color(0xFFD4AF37))
                  .withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: (person.isPerkActive
                        ? const Color(0xFF4ADE80)
                        : const Color(0xFFD4AF37))
                    .withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  person.isPerkActive
                      ? Icons.verified_rounded
                      : Icons.stars_rounded,
                  size: 13,
                  color: person.isPerkActive
                      ? const Color(0xFF4ADE80)
                      : const Color(0xFFD4AF37),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    person.perkDescription,
                    style: TextStyle(
                      fontSize: 9.8,
                      fontWeight: FontWeight.w600,
                      color: person.isPerkActive
                          ? const Color(0xFF4ADE80)
                          : const Color(0xFFF3E5AB),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          if (!person.isDating)
            SizedBox(
              height: 33,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      canStart ? accent : const Color(0xFF252C3A),
                  foregroundColor: canStart ? Colors.black : Colors.white38,
                  disabledBackgroundColor: const Color(0xFF252C3A),
                  disabledForegroundColor: Colors.white38,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: canStart ? () => widget.onStartDating(person) : null,
                icon: const Icon(Icons.favorite_border_rounded, size: 15),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Tanış & İlişki Başlat • ${MoneyFormatter.formatTl(RelationshipModel.startDatingCost)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            )
          else
            _buildDatingControls(person),
        ],
      ),
    );
  }

  Widget _buildDatingControls(RelationshipModel person) {
    final level = person.relationshipLevel;
    final barColor = level >= RelationshipModel.activePerkThreshold
        ? const Color(0xFF4ADE80)
        : (level < 20
            ? const Color(0xFFFF4D4F)
            : const Color(0xFFF472B6));

    final isMaxAffection = level >= 100;
    final dinnerUsedThisWeek = person.lastDinnerWeek >= widget.currentWeek;
    final giftUsedThisWeek = person.lastGiftWeek >= widget.currentWeek;
    final canDinner = !isMaxAffection &&
        !dinnerUsedThisWeek &&
        widget.currentBalance >= RelationshipModel.dinnerCost;
    final canGift = !isMaxAffection &&
        !giftUsedThisWeek &&
        widget.ownedJewelryCount > 0;
    final canSpendAp = !isMaxAffection && widget.actionPoints > 0;
    final canYacht = !isMaxAffection &&
        widget.ownsAnyYacht &&
        widget.currentBalance >= RelationshipModel.yachtTripCost;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'İlgi Seviyesi: %$level',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: barColor,
              ),
            ),
            if (level < 20)
              const Text(
                'KRİTİK • İHBAR RİSKİ!',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFFF4D4F),
                ),
              )
            else if (person.isPerkActive)
              const Text(
                'AVANTAJ AKTİF ✓',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF4ADE80),
                ),
              )
            else if (person.weeksNeglected >= 2)
              const Text(
                'İhmal Edildi!',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFF59E0B),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: person.affectionFraction,
            minHeight: 5.5,
            backgroundColor: const Color(0xFF232937),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _interactionButton(
                label: dinnerUsedThisWeek
                    ? 'Bu Hafta Çıkıldı ✓'
                    : (isMaxAffection ? 'İlgi Maks (%100)' : 'Yemeğe Çıkar'),
                sub: dinnerUsedThisWeek
                    ? 'Haftalık limit doldu'
                    : (isMaxAffection ? 'Tam seviye' : '450 TL • +14'),
                icon: dinnerUsedThisWeek
                    ? Icons.check_circle_outline_rounded
                    : Icons.restaurant_rounded,
                color: const Color(0xFFF472B6),
                enabled: canDinner,
                onTap: () => widget.onInteractRelationship(
                  person,
                  RelationshipInteractionType.dinner,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _interactionButton(
                label: giftUsedThisWeek
                    ? 'Bu Hafta Verildi ✓'
                    : (isMaxAffection ? 'İlgi Maks (%100)' : 'Hediye Ver'),
                sub: giftUsedThisWeek
                    ? 'Haftalık limit doldu'
                    : (isMaxAffection
                        ? 'Tam seviye'
                        : (canGift
                            ? 'Elde: ${widget.ownedJewelryCount} • Seç & Ver'
                            : 'Mücevher Yok')),
                icon: giftUsedThisWeek
                    ? Icons.check_circle_outline_rounded
                    : Icons.diamond_rounded,
                color: const Color(0xFFD4AF37),
                enabled: canGift,
                onTap: () => widget.onInteractRelationship(
                  person,
                  RelationshipInteractionType.giftJewelry,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _interactionButton(
                label: isMaxAffection ? 'İlgi Maks (%100)' : 'AP Harca',
                sub: isMaxAffection
                    ? 'Tam seviye'
                    : (canSpendAp ? '1 AP • +18' : 'AP Bitti'),
                icon: Icons.bolt_rounded,
                color: const Color(0xFF38BDF8),
                enabled: canSpendAp,
                onTap: () => widget.onInteractRelationship(
                  person,
                  RelationshipInteractionType.spendTimeAp,
                ),
              ),
            ),
          ],
        ),
        if (widget.ownsAnyYacht) ...[
          const SizedBox(height: 6),
          SizedBox(
            height: 30,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    canYacht ? const Color(0xFF2DD4BF) : Colors.white38,
                side: BorderSide(
                  color: canYacht
                      ? const Color(0xFF2DD4BF).withValues(alpha: 0.75)
                      : const Color(0xFF2A3142),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: canYacht
                  ? () => widget.onInteractRelationship(
                        person,
                        RelationshipInteractionType.yachtTrip,
                      )
                  : null,
              icon: const Icon(Icons.sailing_rounded, size: 14),
              label: const Text(
                'Yatta Özel Kaçamak • 1.500 TL (+28 İlgi)',
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _interactionButton({
    required String label,
    required String sub,
    required IconData icon,
    required Color color,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 44,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: enabled ? color : Colors.white38,
          disabledForegroundColor: Colors.white38,
          backgroundColor:
              enabled ? color.withValues(alpha: 0.12) : const Color(0xFF151923),
          side: BorderSide(
            color: enabled ? color.withValues(alpha: 0.7) : const Color(0xFF2A3142),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: enabled ? onTap : null,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 12),
                  const SizedBox(width: 3),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                sub,
                style: TextStyle(
                  fontSize: 8.5,
                  color: enabled ? Colors.white70 : Colors.white38,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.2,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
