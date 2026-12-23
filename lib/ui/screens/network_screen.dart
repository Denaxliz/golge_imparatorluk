import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/models/contact_model.dart';

class NetworkScreen extends StatelessWidget {
  final List<ContactModel> contacts;
  final double currentNetwork;
  final void Function(ContactModel contact) onRecruit;

  const NetworkScreen({
    super.key,
    required this.contacts,
    required this.currentNetwork,
    required this.onRecruit,
  });

  @override
  Widget build(BuildContext context) {
    final recruitedCount = contacts.where((c) => c.isRecruited).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'GÖLGE MECLİSİ & AĞ',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.2,
                color: Color(0xFFD4AF37),
                fontWeight: FontWeight.bold,
              ),
            ),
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
                    color: contact.isRecruited
                        ? const Color(0xFFD4AF37)
                        : accentColor.withValues(alpha: 0.45),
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
}