import 'package:material_ui/material_ui.dart';
import '../../data/models/crisis_card_model.dart';

class CrisisScreen extends StatelessWidget {
  final CrisisCardModel currentCard;
  final int cardNumber;
  final int totalCards;
  final void Function(CrisisChoice choice) onChoose;

  const CrisisScreen({
    super.key,
    required this.currentCard,
    required this.cardNumber,
    required this.totalCards,
    required this.onChoose,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'KRİZ MASASI • DOSYA $cardNumber/$totalCards',
              style: const TextStyle(
                fontSize: 11,
                letterSpacing: 1.3,
                color: Color(0xFFC0392B),
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFC0392B)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                currentCard.source,
                style: const TextStyle(
                  fontSize: 9,
                  color: Color(0xFFE74C3C),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        // Eski Dosya Kâğıdı Hissinde Kart
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1D24),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF3A3F4B), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentCard.title,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFF3E5AB),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Divider(color: Color(0xFF2D3340)),
                            const SizedBox(height: 12),
                            Text(
                              currentCard.description,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.5,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            const Text(
                              'KARARINI DAMGALA:',
                              style: TextStyle(
                                fontSize: 10,
                                letterSpacing: 1.5,
                                color: Colors.white38,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Seçenek A
                            _buildStampOption(
                              choice: currentCard.optionA,
                              accentColor: const Color(0xFFD4AF37),
                              onTap: () => onChoose(currentCard.optionA),
                            ),
                            const SizedBox(height: 10),
                            // Seçenek B
                            _buildStampOption(
                              choice: currentCard.optionB,
                              accentColor: const Color(0xFFC0392B),
                              onTap: () => onChoose(currentCard.optionB),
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
        ),
      ],
    );
  }

  Widget _buildStampOption({
    required CrisisChoice choice,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF12151C),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: accentColor.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  choice.label,
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: accentColor, width: 1.8),
                  borderRadius: BorderRadius.circular(6),
                  color: accentColor.withValues(alpha: 0.12),
                ),
                child: Text(
                  choice.stampText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}