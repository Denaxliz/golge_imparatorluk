import 'package:material_ui/material_ui.dart';
import '../models/game_mode_model.dart';
import '../services/localization_service.dart';
import 'mode_locked_dialog.dart';

/// İlk açılışta, Profil'de ve "Yeniden Başla" öncesinde Standart, Karanlık/Zor,
/// Sonsuz Mod ve VIP Özel Sandbox seçimini sıralı kilit kontrolüyle sunan bileşen.
class GameModeSelector extends StatelessWidget {
  final GameMode selectedMode;
  final ValueChanged<GameMode> onModeSelected;
  final ModeUnlockProgress unlockProgress;
  final bool isVip;
  final VoidCallback? onOpenVipStore;
  final String? headerTitle;

  const GameModeSelector({
    super.key,
    required this.selectedMode,
    required this.onModeSelected,
    this.unlockProgress = const ModeUnlockProgress(),
    this.isVip = false,
    this.onOpenVipStore,
    this.headerTitle,
  });

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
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
            headerTitle ?? loc.t('setup_choose_mode'),
            style: const TextStyle(
              fontSize: 10.5,
              letterSpacing: 1.1,
              color: Color(0xFFD4AF37),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < GameMode.values.length; i++) ...[
            _buildModeOption(context, GameMode.values[i]),
            if (i < GameMode.values.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildModeOption(BuildContext context, GameMode mode) {
    final isUnlocked = unlockProgress.isModeUnlocked(mode, isVip: isVip);
    final isSelected = isUnlocked && mode == selectedMode;
    final accent = mode.accentColor;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () {
          if (isUnlocked) {
            onModeSelected(mode);
          } else {
            ModeLockedDialog.show(
              context,
              mode: mode,
              unlockProgress: unlockProgress,
              onOpenVipStore: onOpenVipStore,
            );
          }
        },
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: !isUnlocked
                ? const Color(0xFF0C0F16)
                : (isSelected
                    ? accent.withValues(alpha: 0.14)
                    : const Color(0xFF10131A)),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: !isUnlocked
                  ? const Color(0xFF222836)
                  : (isSelected ? accent : const Color(0xFF252C3A)),
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Opacity(
            opacity: isUnlocked ? 1.0 : 0.62,
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: (!isUnlocked ? Colors.white24 : accent)
                        .withValues(alpha: isSelected ? 0.24 : 0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    isUnlocked ? mode.icon : Icons.lock_rounded,
                    size: 18,
                    color: isUnlocked ? accent : Colors.white54,
                  ),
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
                                color: !isUnlocked
                                    ? Colors.white60
                                    : (isSelected
                                        ? Colors.white
                                        : Colors.white70),
                              ),
                            ),
                          ),
                          if (!isUnlocked)
                            const Icon(
                              Icons.lock_rounded,
                              size: 15,
                              color: Color(0xFFD4AF37),
                            )
                          else if (isSelected)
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
                      if (!isUnlocked) ...[
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD4AF37)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: const Color(0xFFD4AF37)
                                  .withValues(alpha: 0.5),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            unlockProgress.lockBadgeLabel(mode),
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFF3E5AB),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
