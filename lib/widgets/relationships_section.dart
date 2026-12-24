import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/relationship_model.dart';

/// Manken, Gazeteci, Avukat ve İş Kadını karakterleriyle ilişkileri,
/// hikâye avantajlarını ve etkileşimleri yöneten Cemiyet & İlişkiler bileşeni.
class RelationshipsSection extends StatelessWidget {
  final List<RelationshipModel> relationships;
  final bool ownsAnyYacht;
  final int ownedJewelryCount;
  final double currentBalance;
  final void Function(RelationshipModel person) onStartDating;
  final void Function(
    RelationshipModel person,
    RelationshipInteractionType type,
  ) onInteract;

  const RelationshipsSection({
    super.key,
    required this.relationships,
    required this.ownsAnyYacht,
    required this.ownedJewelryCount,
    required this.currentBalance,
    required this.onStartDating,
    required this.onInteract,
  });

  @override
  Widget build(BuildContext context) {
    final activeCount = relationships.where((r) => r.isDating).length;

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
              const Expanded(
                child: Text(
                  'İLİŞKİLER & CEMİYET HİKÂYESİ',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.1,
                    color: Color(0xFFF472B6),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'Aktif: $activeCount / ${relationships.length}',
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
            'İlgi seviyesi %70\'e ulaştığında karakterin özel avantajı açılır. Uzun süre ihmal edilen ilişkiler magazin krizi doğurabilir.',
            style: TextStyle(fontSize: 11, color: Colors.white54, height: 1.35),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < relationships.length; i++) ...[
            _buildRelationshipCard(relationships[i]),
            if (i < relationships.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildRelationshipCard(RelationshipModel person) {
    final accent = person.accentColor;
    final canStart = currentBalance >= RelationshipModel.startDatingCost;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: person.isNeglectedWarning
            ? const Color(0xFF21141B)
            : const Color(0xFF10131A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: person.isNeglectedWarning
              ? const Color(0xFFFF6B6B)
              : (person.isPerkActive
                  ? const Color(0xFF4ADE80)
                  : (person.isDating
                      ? accent.withValues(alpha: 0.7)
                      : const Color(0xFF252D3D))),
          width: person.isDating ? 1.3 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: accent.withValues(alpha: 0.18),
                child: Icon(person.icon, size: 18, color: accent),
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
                            person.profession.toUpperCase(),
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      person.tabloidRiskLabel,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            person.story,
            style: const TextStyle(
              fontSize: 11,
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
                    person.perkSummary,
                    style: TextStyle(
                      fontSize: 10,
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
          const SizedBox(height: 10),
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
                onPressed: canStart ? () => onStartDating(person) : null,
                icon: const Icon(Icons.favorite_border_rounded, size: 15),
                label: Text(
                  'Tanış & İlişki Başlat • ${MoneyFormatter.formatTl(RelationshipModel.startDatingCost)}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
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
    final pct = person.affection.round();
    final barColor = person.affection >= RelationshipModel.activePerkThreshold
        ? const Color(0xFF4ADE80)
        : (person.affection < 35
            ? const Color(0xFFFF4D4F)
            : const Color(0xFFF472B6));

    final canDinner = currentBalance >= RelationshipModel.dinnerCost;
    final canYacht =
        ownsAnyYacht && currentBalance >= RelationshipModel.yachtTripCost;
    final canGift = ownedJewelryCount > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'İlgi & Sadakat: %$pct',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: barColor,
              ),
            ),
            if (person.isNeglectedWarning)
              const Text(
                'İhmal Edildi • Magazin Riski!',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFFF6B6B),
                ),
              )
            else if (person.isPerkActive)
              const Text(
                'AVANTAJ AKTİF ✓',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF4ADE80),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: person.affectionFraction,
            minHeight: 5,
            backgroundColor: const Color(0xFF232937),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _interactionButton(
                label: 'Akşam Yemeği',
                sub: '450 TL',
                icon: Icons.restaurant_rounded,
                color: const Color(0xFFF472B6),
                enabled: canDinner,
                onTap: () =>
                    onInteract(person, RelationshipInteractionType.dinner),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _interactionButton(
                label: 'Yatta Tatil',
                sub: ownsAnyYacht ? '1.500 TL' : 'Yat Gerekli',
                icon: Icons.sailing_rounded,
                color: const Color(0xFF2DD4BF),
                enabled: canYacht,
                onTap: () =>
                    onInteract(person, RelationshipInteractionType.yachtTrip),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _interactionButton(
                label: 'Mücevher Ver',
                sub: canGift ? 'Elde: $ownedJewelryCount' : 'Mücevher Yok',
                icon: Icons.diamond_rounded,
                color: const Color(0xFFD4AF37),
                enabled: canGift,
                onTap: () =>
                    onInteract(person, RelationshipInteractionType.giftJewelry),
              ),
            ),
          ],
        ),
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
}
