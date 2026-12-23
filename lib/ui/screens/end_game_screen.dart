import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';

class EndGameScreen extends StatelessWidget {
  final bool isVictory;
  final String title;
  final String description;
  final int weeksSurvived;
  final double finalBalance;
  final VoidCallback onRestart;

  const EndGameScreen({
    super.key,
    required this.isVictory,
    required this.title,
    required this.description,
    required this.weeksSurvived,
    required this.finalBalance,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isVictory ? const Color(0xFFD4AF37) : const Color(0xFFE74C3C);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 48).clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      isVictory ? Icons.workspace_premium : Icons.gavel,
                      size: 72,
                      color: accent,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isVictory ? 'ZAFER' : 'OYUN BİTTİ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        letterSpacing: 2.5,
                        color: accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.white70),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161A22),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF262C3A)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Hayatta Kalınan Süre: $weeksSurvived Hafta',
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Kalan Bakiye: ${MoneyFormatter.format(finalBalance)}',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              color: Color(0xFF4ADE80),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: onRestart,
                      child: const Text(
                        'YENİDEN BAŞLA',
                        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}