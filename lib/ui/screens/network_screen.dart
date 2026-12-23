import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/models/contact_model.dart';

class NetworkScreen extends StatelessWidget {
  final List<ContactModel> contacts;
  final double currentNetwork;
  final void Function(ContactModel contact) onRecruit;
  final void Function(ContactModel contact) onPayHushMoney;

  const NetworkScreen({
    super.key,
    required this.contacts,
    required this.currentNetwork,
    required this.onRecruit,
    required this.onPayHushMoney,
  });

  @override
  Widget build(BuildContext context) {
    final recruitedCount = contacts.where((c) => c.isRecruited).length;
    final lowLoyaltyCount = contacts.where((c) => c.isLowLoyalty).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'GÖLGE MECLİSİ & AĞ',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.2,
                  color: Color(0xFFD4AF37),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (lowLoyaltyCount > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF4D4F).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFFF4D4F).withValues(alpha: 0.7),
                  ),
                ),
                child: Text(
                  '$lowLoyaltyCount RİSKLİ',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFFF4D4F),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              'Bağlı: $recruitedCount / ${contacts.length}',
              style: const TextStyle(fontSize: 11, color: Colors.white60),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: contacts.length,
            itemBuilder: (context, index) {
              final contact = contacts[index];
              final isBoss = contact.layer == ContactLayer.boss;
              final isUnderground = contact.layer == ContactLayer.underground;

              // İlk kodomanı devralmak için en az %20 Gölge Ağı gerekir
              final bossLocked = isBoss && currentNetwork < 0.20 && !contact.isRecruited;

              Color accentColor = const Color(0xFF4ADE80); // Resmi
              String layerTag = 'RESMİ';
              if (isUnderground) {
                accentColor = const Color(0xFFC084FC); // Yeraltı
                layerTag = 'YERALTI';
              } else if (isBoss) {
                accentColor = const Color(0xFFE74C3C); // Kodoman
                layerTag = 'KODOMAN';
              }

              return Card(
                color: const Color(0xFF161A22),
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: contact.isLowLoyalty
                        ? const Color(0xFFFF4D4F)
                        : (contact.isRecruited
                            ? const Color(0xFFD4AF37)
                            : accentColor.withValues(alpha: 0.45)),
                    width: contact.isLowLoyalty ? 1.5 : 1.0,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  contact.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  contact.role,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: accentColor.withValues(alpha: 0.6)),
                            ),
                            child: Text(
                              layerTag,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: accentColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        contact.perk,
                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Radar: ${contact.radarImpact <= 0 ? '' : '+'}${(contact.radarImpact * 100).round()}%  •  Ağ: +${(contact.networkGain * 100).round()}%',
                            style: const TextStyle(fontSize: 11, color: Colors.white60),
                          ),
                          if (contact.isRecruited)
                            const Chip(
                              label: Text(
                                'KONTROLDE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              backgroundColor: Color(0xFFD4AF37),
                              visualDensity: VisualDensity.compact,
                            )
                          else
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: bossLocked ? Colors.grey : accentColor,
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              onPressed: bossLocked ? null : () => onRecruit(contact),
                              child: Text(
                                bossLocked
                                    ? 'Ağ %20 Gerekli'
                                    : (isBoss
                                        ? 'Devral • ${MoneyFormatter.format(contact.bribeCost)}'
                                        : 'Bağla • ${MoneyFormatter.format(contact.bribeCost)}'),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ),
                        ],
                      ),
                      if (contact.isRecruited) ...[
                        const SizedBox(height: 10),
                        _buildLoyaltyPanel(contact),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLoyaltyPanel(ContactModel contact) {
    final loyaltyPct = contact.loyalty.round();
    final Color barColor;
    if (contact.isLowLoyalty) {
      barColor = const Color(0xFFFF4D4F);
    } else if (contact.loyalty < 65) {
      barColor = const Color(0xFFF39C12);
    } else {
      barColor = const Color(0xFF4ADE80);
    }
    final isFull = contact.loyalty >= 99.5;

    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: contact.isLowLoyalty
            ? const Color(0xFF231419)
            : const Color(0xFF10141C),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: contact.isLowLoyalty
              ? const Color(0xFFFF4D4F).withValues(alpha: 0.6)
              : const Color(0xFF252D3D),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    contact.isLowLoyalty
                        ? Icons.warning_amber_rounded
                        : Icons.verified_user_outlined,
                    size: 13,
                    color: barColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    contact.isLowLoyalty
                        ? 'Sadakat: %$loyaltyPct • DÜŞÜK!'
                        : 'Sadakat: %$loyaltyPct',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: barColor,
                    ),
                  ),
                ],
              ),
              Text(
                'Haftalık Pay: ${MoneyFormatter.format(contact.upkeep)}',
                style: const TextStyle(fontSize: 10, color: Colors.white54),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: contact.loyaltyFraction,
              minHeight: 5,
              backgroundColor: const Color(0xFF232937),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 30,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isFull
                    ? const Color(0xFF1E3A2F)
                    : (contact.isLowLoyalty
                        ? const Color(0xFFFF4D4F)
                        : const Color(0xFF262E3F)),
                foregroundColor: isFull
                    ? const Color(0xFF4ADE80)
                    : (contact.isLowLoyalty
                        ? Colors.white
                        : const Color(0xFFD4AF37)),
                disabledBackgroundColor: const Color(0xFF1E3A2F),
                disabledForegroundColor: const Color(0xFF4ADE80),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              onPressed: isFull ? null : () => onPayHushMoney(contact),
              icon: Icon(
                isFull ? Icons.check_circle_outline : Icons.payments_outlined,
                size: 14,
              ),
              label: Text(
                isFull
                    ? 'Sadakat Tam (%100)'
                    : 'Sus Payı Öde • ${MoneyFormatter.format(contact.hushMoneyCost)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}