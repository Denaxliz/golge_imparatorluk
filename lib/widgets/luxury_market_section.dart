import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/luxury_asset_model.dart';

/// Araba, Ev, Yat ve Mücevher varlıklarını alıp satmayı, toplam Prestij
/// puanını, cemiyet statüsünü ve haftalık özel davet mekanizmasını gösteren bileşen.
class LuxuryMarketSection extends StatefulWidget {
  final List<LuxuryAssetModel> assets;
  final int totalPrestige;
  final double currentBalance;
  final bool canHostParty;
  final bool partyUsedThisWeek;
  final VoidCallback? onOpenPartyDialog;
  final void Function(LuxuryAssetModel asset) onBuyAsset;
  final void Function(LuxuryAssetModel asset) onSellAsset;

  const LuxuryMarketSection({
    super.key,
    required this.assets,
    required this.totalPrestige,
    required this.currentBalance,
    this.canHostParty = false,
    this.partyUsedThisWeek = false,
    this.onOpenPartyDialog,
    required this.onBuyAsset,
    required this.onSellAsset,
  });

  @override
  State<LuxuryMarketSection> createState() => _LuxuryMarketSectionState();
}

class _LuxuryMarketSectionState extends State<LuxuryMarketSection> {
  LuxuryCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final ownedCount = widget.assets.fold<int>(
      0,
      (sum, a) => sum + a.ownedCount,
    );
    final totalUpkeep = widget.assets.fold<double>(
      0.0,
      (sum, a) => sum + a.totalWeeklyUpkeep,
    );
    final statusInfo =
        LuxuryAssetCatalog.statusInfoForPrestige(widget.totalPrestige);
    final statusProgress = statusInfo.progressFor(widget.totalPrestige);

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
              const Expanded(
                child: Text(
                  'YAŞAM & PRESTİJ PAZARI',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.1,
                    color: Color(0xFFD4AF37),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusInfo.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: statusInfo.color.withValues(alpha: 0.72),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusInfo.icon, size: 11, color: statusInfo.color),
                    const SizedBox(width: 4),
                    Text(
                      statusInfo.title,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        color: statusInfo.color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Cemiyet Statüsü İlerleme Şeridi
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF10131A),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: statusInfo.color.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        statusInfo.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusInfo.nextThreshold != null
                          ? '${widget.totalPrestige}/${statusInfo.nextThreshold} P'
                          : 'ZİRVE',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: statusInfo.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: statusProgress,
                    minHeight: 4.5,
                    backgroundColor: const Color(0xFF252D3D),
                    valueColor: AlwaysStoppedAnimation<Color>(statusInfo.color),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Prestij & Bakım Özet Şeridi
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF10131A),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF252D3D)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    label: 'PRESTİJ PUANI',
                    value: '${widget.totalPrestige} P',
                    color: const Color(0xFFD4AF37),
                  ),
                ),
                Container(width: 1, height: 24, color: const Color(0xFF252D3D)),
                Expanded(
                  child: _buildStatItem(
                    label: 'VARLIKLAR',
                    value: '$ownedCount Adet',
                    color: const Color(0xFF38BDF8),
                  ),
                ),
                Container(width: 1, height: 24, color: const Color(0xFF252D3D)),
                Expanded(
                  child: _buildStatItem(
                    label: 'LÜKS BAKIM',
                    value: '${MoneyFormatter.formatTl(totalUpkeep)}/hf',
                    color: const Color(0xFFFF6B6B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Haftalık Özel Davet / Yatta Parti Butonu
          if (widget.onOpenPartyDialog != null) ...[
            SizedBox(
              width: double.infinity,
              height: 38,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      (widget.canHostParty && !widget.partyUsedThisWeek)
                          ? const Color(0xFFF472B6)
                          : const Color(0xFF1E2432),
                  foregroundColor:
                      (widget.canHostParty && !widget.partyUsedThisWeek)
                          ? Colors.black
                          : Colors.white54,
                  disabledBackgroundColor: const Color(0xFF1E2432),
                  disabledForegroundColor: Colors.white54,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color: (widget.canHostParty && !widget.partyUsedThisWeek)
                          ? const Color(0xFFF472B6)
                          : const Color(0xFF2F374B),
                    ),
                  ),
                ),
                onPressed: (widget.canHostParty && !widget.partyUsedThisWeek)
                    ? widget.onOpenPartyDialog
                    : null,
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
                        ? 'ÖZEL DAVET / PARTİ • BU HAFTA DÜZENLENDİ'
                        : (widget.canHostParty
                            ? 'ÖZEL DAVET / YATTA PARTİ VER (HAFTADA 1)'
                            : 'ÖZEL DAVET / PARTİ (EN AZ 1 EV VEYA YAT GEREKİR)'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],

          // 4 Kategori Filtresi
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildCategoryChip(null, 'Tümü', const Color(0xFFD4AF37)),
                const SizedBox(width: 6),
                for (final cat in LuxuryCategory.values) ...[
                  _buildCategoryChip(cat, cat.shortLabelTr, cat.color),
                  if (cat != LuxuryCategory.values.last)
                    const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Varlık Kartları
          for (int i = 0; i < filtered.length; i++) ...[
            _buildLuxuryCard(filtered[i]),
            if (i < filtered.length - 1) const SizedBox(height: 9),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8.5,
              color: Colors.white54,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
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

  Widget _buildLuxuryCard(LuxuryAssetModel asset) {
    final catColor = asset.categoryType.color;
    final canAfford = widget.currentBalance >= asset.buyPrice;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF10131A),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: asset.isOwned
              ? catColor.withValues(alpha: 0.75)
              : const Color(0xFF252D3D),
          width: asset.isOwned ? 1.3 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: catColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(asset.categoryType.icon, size: 18, color: catColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      asset.subtitle,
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
              if (asset.isOwned) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ADE80).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color(0xFF4ADE80).withValues(alpha: 0.7),
                    ),
                  ),
                  child: Text(
                    asset.allowMultiple ? 'ELDE: ${asset.ownedCount}' : 'SENİN',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF4ADE80),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                'Prestij: +${asset.prestigePoints}',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD4AF37),
                ),
              ),
              Text(
                'Bakım: ${MoneyFormatter.formatTl(asset.weeklyUpkeep)}/hf',
                style: const TextStyle(fontSize: 10, color: Colors.white60),
              ),
              Text(
                'Radar: +%${(asset.radarImpact * 100).round()}',
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFFFF6B6B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (asset.isOwned) ...[
                Expanded(
                  child: SizedBox(
                    height: 31,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF4ADE80),
                        side: BorderSide(
                          color:
                              const Color(0xFF4ADE80).withValues(alpha: 0.65),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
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
                    height: 31,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAfford
                            ? const Color(0xFFD4AF37)
                            : const Color(0xFF252C3A),
                        foregroundColor:
                            canAfford ? Colors.black : Colors.white38,
                        disabledBackgroundColor: const Color(0xFF252C3A),
                        disabledForegroundColor: Colors.white38,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed:
                          canAfford ? () => widget.onBuyAsset(asset) : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Satın Al • ${MoneyFormatter.formatTl(asset.buyPrice)}',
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
    );
  }
}
