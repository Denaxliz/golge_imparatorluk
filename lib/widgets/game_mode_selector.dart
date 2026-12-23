import 'package:material_ui/material_ui.dart';
import '../models/game_mode_model.dart';

/// İlk açılışta ve "Yeniden Başla" öncesinde Standart, Karanlık/Zor ve
/// Sonsuz Mod seçimini sunan modüler zorluk seçici bileşeni.
class GameModeSelector extends StatelessWidget {
  final GameMode selectedMode;
  final ValueChanged<GameMode> onModeSelected;
  final String headerTitle;

  const GameModeSelector({
    super.key,
    required this.selectedMode,
    required this.onModeSelected,
    this.headerTitle = 'ZORLUK / OYUN MODU SEÇ',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            headerTitle,
            style: const TextStyle(
              fontSize: 10.5,
              letterSpacing: 1.1,
              color: Color(0xFFD4AF37),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < GameMode.values.length; i++) ...[
            _buildModeOption(GameMode.values[i]),
            if (i < GameMode.values.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildModeOption(GameMode mode) {
    final isSelected = mode == selectedMode;
    final accent = mode.accentColor;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => onModeSelected(mode),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected
                ? accent.withValues(alpha: 0.14)
                : const Color(0xFF10131A),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? accent : const Color(0xFF252C3A),
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isSelected ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(mode.icon, size: 18, color: accent),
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
                            mode.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.white70,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: accent,
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mode.description,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Colors.white60,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
