import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../data/lifestyle_items.dart';
import 'tactile_card.dart';

/// Genişletilmiş Yaşam Bölgesi (4 kategori: Mülkler & Sığınaklar, Araçlar & Ulaşım,
/// Koleksiyon & Sanat, Kişisel Ekip & Koruma) satın alma / ikinci el satış bölümü.
class LifestyleZoneSection extends StatefulWidget {
  final Set<String> ownedIds;
  final double currentBalance;
  final void Function(LifestyleItem item) onBuy;
  final void Function(LifestyleItem item) onSell;
  final VoidCallback? onOpenCashflow;
  final LifestyleCategory? fixedCategory;

  const LifestyleZoneSection({
    super.key,
    required this.ownedIds,
    required this.currentBalance,
    required this.onBuy,
    required this.onSell,
    this.onOpenCashflow,
    this.fixedCategory,
  });

  @override
  State<LifestyleZoneSection> createState() => _LifestyleZoneSectionState();
}

class _LifestyleZoneSectionState extends State<LifestyleZoneSection> {
  LifestyleCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final activeCategory = widget.fixedCategory ?? _selectedCategory;
    final visibleItems =
        LifestyleItemsCatalog.itemsForCategory(activeCategory);
    if (widget.fixedCategory != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < visibleItems.length; i++) ...[
            _buildItemCard(visibleItems[i]),
            if (i < visibleItems.length - 1) const SizedBox(height: 10),
          ],
        ],
      );
    }
    final ownedItems = LifestyleItemsCatalog.allItems
        .where((i) => widget.ownedIds.contains(i.id))
        .toList();
    final totalIncome =
        ownedItems.fold<double>(0.0, (sum, i) => sum + i.weeklyIncome);
    final totalUpkeep =
        ownedItems.fold<double>(0.0, (sum, i) => sum + i.weeklyUpkeep);
    final netFlow = totalIncome - totalUpkeep;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF131722),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst başlık & Haftalık Bilanço kısayolu
          Row(
            children: [
              const Icon(
                Icons.diamond_outlined,
                size: 17,
                color: Color(0xFFD4AF37),
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GENİŞLETİLMİŞ YAŞAM BÖLGESİ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.2,
                        letterSpacing: 0.9,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                    Text(
                      'Sığınaklar, araçlar, sanat koleksiyonu ve kişisel ekip',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 9.8, color: Colors.white54),
                    ),
                  ],
                ),
              ),
              if (widget.onOpenCashflow != null)
                TactileCard(
                  onTap: widget.onOpenCashflow,
                  borderRadius: BorderRadius.circular(8),
                  splashColor:
                      const Color(0xFFD4AF37).withValues(alpha: 0.22),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.7),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          size: 13,
                          color: Color(0xFFD4AF37),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Bilanço',
                          style: TextStyle(
                            fontSize: 10,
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

          // Özet rozetleri
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: [
              _summaryChip(
                'Sahip: ${ownedItems.length}/${LifestyleItemsCatalog.allItems.length}',
                const Color(0xFFD4AF37),
              ),
              _summaryChip(
                'Gelir: +${MoneyFormatter.formatTl(totalIncome)}/hf',
                const Color(0xFF4ADE80),
              ),
              _summaryChip(
                'Bakım: -${MoneyFormatter.formatTl(totalUpkeep)}/hf',
                const Color(0xFFFF6B6B),
              ),
              _summaryChip(
                'Net: ${netFlow >= 0 ? "+" : "-"}${MoneyFormatter.formatTl(netFlow.abs())}/hf',
                netFlow >= 0
                    ? const Color(0xFF4ADE80)
                    : const Color(0xFFFF4D4F),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Kategori filtreleri
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _filterChip(null, 'Tümü'),
                const SizedBox(width: 6),
                for (final cat in LifestyleCategory.values) ...[
                  _filterChip(cat, cat.shortLabel),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Varlık Kartları
          for (int i = 0; i < visibleItems.length; i++) ...[
            _buildItemCard(visibleItems[i]),
            if (i < visibleItems.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _filterChip(LifestyleCategory? cat, String label) {
    final selected = _selectedCategory == cat;
    final accent = cat?.color ?? const Color(0xFFD4AF37);
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 10.2,
          fontWeight: FontWeight.bold,
          color: selected ? Colors.black : Colors.white70,
        ),
      ),
      selected: selected,
      selectedColor: accent,
      backgroundColor: const Color(0xFF0E121A),
      side: BorderSide(
        color: selected ? accent : const Color(0xFF2B3244),
      ),
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      onSelected: (_) {
        AppHaptics.selection();
        setState(() => _selectedCategory = cat);
      },
    );
  }

  Widget _buildItemCard(LifestyleItem item) {
    final isOwned = widget.ownedIds.contains(item.id);
    final canAfford = widget.currentBalance >= item.buyPrice;
    final accent = item.category.color;
    final sellPct = (item.sellRatio * 100).round();
    const cardBg = Color(0xFF10131C);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isOwned ? accent.withValues(alpha: 0.08) : cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOwned
              ? accent.withValues(alpha: 0.78)
              : const Color(0xFF262E40),
          width: isOwned ? 1.3 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst noir görsel banner alanı
          SizedBox(
            height: 112,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  item.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: const Color(0xFF161B26),
                    alignment: Alignment.center,
                    child: Icon(
                      item.icon,
                      size: 36,
                      color: accent.withValues(alpha: 0.75),
                    ),
                  ),
                ),
                // Koyu noir gradyan geçişi (yazı okunabilirliği)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x440B0E14),
                        Color(0x660B0E14),
                        Color(0xEE10131C),
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
                // Sol üst kategori etiketi
                Positioned(
                  top: 8,
                  left: 9,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC0C1018),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.65),
                        width: 0.85,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(item.icon, size: 11, color: accent),
                        const SizedBox(width: 4),
                        Text(
                          item.category.shortLabel.toUpperCase(),
                          style: TextStyle(
                            fontSize: 8.6,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.4,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Sağ üst SAHİP rozeti
                if (isOwned)
                  Positioned(
                    top: 8,
                    right: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xDD11281B),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFF4ADE80).withValues(alpha: 0.85),
                          width: 0.9,
                        ),
                      ),
                      child: const Text(
                        'SAHİP',
                        style: TextStyle(
                          fontSize: 8.6,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          color: Color(0xFF4ADE80),
                        ),
                      ),
                    ),
                  ),
                // Görsel alt kenarında başlık & fiyat özeti
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.6,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black,
                              blurRadius: 6,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${item.category.label} • Bakım: -${MoneyFormatter.formatTl(item.weeklyUpkeep)}/hf${item.weeklyIncome > 0 ? " • Gelir: +${MoneyFormatter.formatTl(item.weeklyIncome)}/hf" : ""}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9.8,
                          color: Colors.white70,
                          shadows: [
                            Shadow(color: Colors.black, blurRadius: 5),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Alt içerik & aksiyon butonu
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.bonusDescription,
                  style: TextStyle(
                    fontSize: 10.4,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: isOwned
                      ? OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFFFB4B4),
                            side: BorderSide(
                              color: const Color(0xFFFF4D4F)
                                  .withValues(alpha: 0.65),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () {
                            AppHaptics.medium();
                            widget.onSell(item);
                          },
                          icon: const Icon(Icons.sell_rounded, size: 14),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Sat (%$sellPct) • +${MoneyFormatter.formatTl(item.sellPrice)}',
                              style: const TextStyle(
                                fontSize: 10.6,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        )
                      : ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                canAfford ? accent : const Color(0xFF232A38),
                            foregroundColor:
                                canAfford ? Colors.black : Colors.white38,
                            disabledBackgroundColor: const Color(0xFF232A38),
                            disabledForegroundColor: Colors.white38,
                            shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: canAfford
                        ? () {
                            AppHaptics.medium();
                            widget.onBuy(item);
                          }
                        : null,
                    icon: const Icon(Icons.shopping_bag_outlined, size: 14),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Satın Al • ${MoneyFormatter.formatTl(item.buyPrice)}',
                        style: const TextStyle(
                          fontSize: 10.8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 9.2,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
