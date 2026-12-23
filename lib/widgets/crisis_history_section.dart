import 'package:material_ui/material_ui.dart';
import '../data/models/crisis_card_model.dart';

/// Kriz ekranının alt kısmında son çözülen 5 kriz dosyasını ve
/// verilen kararların özetini gösteren kompakt arşiv bileşeni.
class CrisisHistorySection extends StatelessWidget {
  final List<ResolvedCrisisRecord> records;

  const CrisisHistorySection({
    super.key,
    required this.records,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF12151E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF252C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'SON ÇÖZÜLEN KRİZLER (ARŞİV)',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD4AF37),
                ),
              ),
              Text(
                '${records.length} / 5',
                style: const TextStyle(fontSize: 10, color: Colors.white54),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (records.isEmpty)
            const Text(
              'Henüz kapatılmış bir kriz dosyası yok.',
              style: TextStyle(fontSize: 11, color: Colors.white38),
            )
          else
            Column(
              children: List.generate(records.length, (i) {
                final rec = records[i];
                final color = rec.isCleanClosure
                    ? const Color(0xFF4ADE80)
                    : const Color(0xFFFF6B6B);

                return Container(
                  margin: EdgeInsets.only(
                    bottom: i < records.length - 1 ? 6 : 0,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF171C27),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color.withValues(alpha: 0.35)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'HF ${rec.week}',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 9.5,
                              color: Colors.white54,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              rec.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              '${rec.stampText} • ${rec.outcomeLabel}',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w900,
                                color: color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (rec.resultMessage.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          rec.resultMessage,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Colors.white60,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}
