import 'package:material_ui/material_ui.dart';
import '../models/scenario_model.dart';

/// Yeni oyun açılışında veya sıfırlama penceresinde 3 başlangıç senaryosunu seçtiren kart.
class ScenarioSelector extends StatelessWidget {
  final StartingScenario selectedScenario;
  final ValueChanged<StartingScenario> onSelected;

  const ScenarioSelector({
    super.key,
    required this.selectedScenario,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'BAŞLANGIÇ SENARYOSU SEÇ',
          style: TextStyle(
            fontSize: 10.5,
            letterSpacing: 1.1,
            fontWeight: FontWeight.bold,
            color: Color(0xFFD4AF37),
          ),
        ),
        const SizedBox(height: 8),
        for (final scenario in StartingScenario.values) ...[
          _buildScenarioTile(scenario),
          if (scenario != StartingScenario.values.last)
            const SizedBox(height: 7),
        ],
      ],
    );
  }

  Widget _buildScenarioTile(StartingScenario scenario) {
    final isSelected = selectedScenario == scenario;
    final accent = scenario.color;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => onSelected(scenario),
        child: Ink(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected
                ? accent.withValues(alpha: 0.14)
                : const Color(0xFF141822),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? accent : const Color(0xFF283042),
              width: isSelected ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? accent : const Color(0xFF2B3448),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      scenario.coverImagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Center(
                        child: Icon(
                          scenario.icon,
                          size: 18,
                          color: isSelected ? accent : Colors.white54,
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.45),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scenario.title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.white70,
                      ),
                    ),
                    Text(
                      scenario.summary,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white60,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle_rounded, size: 17, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
