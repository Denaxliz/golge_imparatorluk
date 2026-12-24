import 'package:material_ui/material_ui.dart';
import '../models/difficulty_model.dart';
import '../services/localization_service.dart';
import 'tactile_card.dart';

/// Profil ekranında ses efektleri, arka plan atmosfer müziği, oyun zorluğu ve
/// TR / EN uygulama dili tercihlerini yöneten modüler Ayarlar bileşeni.
class SettingsSection extends StatelessWidget {
  final bool sfxEnabled;
  final bool musicEnabled;
  final ValueChanged<bool> onSfxChanged;
  final ValueChanged<bool> onMusicChanged;
  final GameDifficulty? currentDifficulty;
  final ValueChanged<GameDifficulty>? onDifficultyChanged;
  final AppLanguage? currentLanguage;
  final ValueChanged<AppLanguage>? onLanguageChanged;

  const SettingsSection({
    super.key,
    required this.sfxEnabled,
    required this.musicEnabled,
    required this.onSfxChanged,
    required this.onMusicChanged,
    this.currentDifficulty,
    this.onDifficultyChanged,
    this.currentLanguage,
    this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final activeLang = currentLanguage ?? loc.language;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.t('settings_title'),
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 1.1,
              color: Color(0xFFD4AF37),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            loc.t('settings_subtitle'),
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white54,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          _buildSwitchRow(
            icon: sfxEnabled
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded,
            accentColor: const Color(0xFF4ADE80),
            title: loc.t('settings_sfx'),
            subtitle: loc.t('settings_sfx_sub'),
            value: sfxEnabled,
            onChanged: onSfxChanged,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: Color(0xFF232937), height: 1),
          ),
          _buildSwitchRow(
            icon: musicEnabled
                ? Icons.music_note_rounded
                : Icons.music_off_rounded,
            accentColor: const Color(0xFF38BDF8),
            title: loc.t('settings_music'),
            subtitle: loc.t('settings_music_sub'),
            value: musicEnabled,
            onChanged: onMusicChanged,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: Color(0xFF232937), height: 1),
          ),
          _buildLanguageRow(
            loc: loc,
            activeLang: activeLang,
          ),
          if (currentDifficulty != null && onDifficultyChanged != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(color: Color(0xFF232937), height: 1),
            ),
            _buildDifficultyRow(
              difficulty: currentDifficulty!,
              onChanged: onDifficultyChanged!,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDifficultyRow({
    required GameDifficulty difficulty,
    required ValueChanged<GameDifficulty> onChanged,
  }) {
    final en = LocalizationService.instance.isEnglish;
    final accent = difficulty.accentColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: accent.withValues(alpha: 0.55)),
              ),
              child: Icon(difficulty.icon, size: 18, color: accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    en ? 'Game Difficulty' : 'Oyun Zorluğu',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    difficulty.description,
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
        const SizedBox(height: 9),
        Row(
          children: GameDifficulty.values.map((item) {
            final selected = item == difficulty;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: item == GameDifficulty.standard ? 8 : 0,
                ),
                child: TactileCard(
                  onTap: () => onChanged(item),
                  borderRadius: BorderRadius.circular(9),
                  splashColor: item.accentColor.withValues(alpha: 0.25),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? item.accentColor.withValues(alpha: 0.20)
                          : const Color(0xFF0E121A),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: selected
                            ? item.accentColor
                            : const Color(0xFF2C3446),
                        width: selected ? 1.3 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.icon,
                          size: 14,
                          color: selected ? item.accentColor : Colors.white54,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 11.2,
                            fontWeight: FontWeight.w900,
                            color: selected ? item.accentColor : Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLanguageRow({
    required LocalizationService loc,
    required AppLanguage activeLang,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFD4AF37).withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
            ),
          ),
          child: const Icon(
            Icons.language_rounded,
            size: 18,
            color: Color(0xFFD4AF37),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.t('settings_language'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                loc.t('settings_language_sub'),
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white60,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0E121A),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF2C3446)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: AppLanguage.values.map((lang) {
              final selected = activeLang == lang;
              return InkWell(
                borderRadius: BorderRadius.circular(7),
                onTap: () {
                  if (onLanguageChanged != null) {
                    onLanguageChanged!(lang);
                  } else {
                    loc.setLanguage(lang);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFD4AF37)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    lang.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: selected ? Colors.black : Colors.white60,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchRow({
    required IconData icon,
    required Color accentColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: (value ? accentColor : Colors.white38).withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  (value ? accentColor : Colors.white24).withValues(alpha: 0.5),
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: value ? accentColor : Colors.white54,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white60,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Switch(
          value: value,
          activeThumbColor: const Color(0xFFD4AF37),
          activeTrackColor: const Color(0xFFD4AF37).withValues(alpha: 0.35),
          inactiveThumbColor: Colors.white54,
          inactiveTrackColor: const Color(0xFF232937),
          onChanged: (v) {
            AppHaptics.light();
            onChanged(v);
          },
        ),
      ],
    );
  }
}
