import 'package:material_ui/material_ui.dart';
import '../models/difficulty_model.dart';
import '../services/localization_service.dart';
import 'save_backup_section.dart';
import 'tactile_card.dart';

/// Üst bardaki dişli çark (Ayarlar) butonuna tıklandığında açılan
/// şık ve taşma korumalı `ModalBottomSheet` Ayarlar paneli.
class SettingsBottomSheet extends StatefulWidget {
  final bool initialSfxEnabled;
  final bool initialMusicEnabled;
  final bool initialHapticsEnabled;
  final GameDifficulty initialDifficulty;
  final AppLanguage initialLanguage;
  final Future<void> Function(bool enabled) onSfxChanged;
  final Future<void> Function(bool enabled) onMusicChanged;
  final Future<void> Function(bool enabled) onHapticsChanged;
  final Future<void> Function(GameDifficulty difficulty) onDifficultyChanged;
  final Future<void> Function(AppLanguage language) onLanguageChanged;
  final VoidCallback? onReplayIntro;
  final Future<String?> Function() onExportBackupCode;
  final Future<String?> Function(String code) onImportBackupCode;

  const SettingsBottomSheet({
    super.key,
    required this.initialSfxEnabled,
    required this.initialMusicEnabled,
    required this.initialHapticsEnabled,
    required this.initialDifficulty,
    required this.initialLanguage,
    required this.onSfxChanged,
    required this.onMusicChanged,
    required this.onHapticsChanged,
    required this.onDifficultyChanged,
    required this.onLanguageChanged,
    this.onReplayIntro,
    required this.onExportBackupCode,
    required this.onImportBackupCode,
  });

  static Future<void> show(
    BuildContext context, {
    required bool sfxEnabled,
    required bool musicEnabled,
    required bool hapticsEnabled,
    required GameDifficulty difficulty,
    required AppLanguage language,
    required Future<void> Function(bool enabled) onSfxChanged,
    required Future<void> Function(bool enabled) onMusicChanged,
    required Future<void> Function(bool enabled) onHapticsChanged,
    required Future<void> Function(GameDifficulty difficulty) onDifficultyChanged,
    required Future<void> Function(AppLanguage language) onLanguageChanged,
    VoidCallback? onReplayIntro,
    required Future<String?> Function() onExportBackupCode,
    required Future<String?> Function(String code) onImportBackupCode,
  }) {
    AppHaptics.light();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SettingsBottomSheet(
        initialSfxEnabled: sfxEnabled,
        initialMusicEnabled: musicEnabled,
        initialHapticsEnabled: hapticsEnabled,
        initialDifficulty: difficulty,
        initialLanguage: language,
        onSfxChanged: onSfxChanged,
        onMusicChanged: onMusicChanged,
        onHapticsChanged: onHapticsChanged,
        onDifficultyChanged: onDifficultyChanged,
        onLanguageChanged: onLanguageChanged,
        onReplayIntro: onReplayIntro,
        onExportBackupCode: onExportBackupCode,
        onImportBackupCode: onImportBackupCode,
      ),
    );
  }

  @override
  State<SettingsBottomSheet> createState() => _SettingsBottomSheetState();
}

class _SettingsBottomSheetState extends State<SettingsBottomSheet> {
  late bool _sfxEnabled;
  late bool _musicEnabled;
  late bool _hapticsEnabled;
  late GameDifficulty _difficulty;
  late AppLanguage _language;

  @override
  void initState() {
    super.initState();
    _sfxEnabled = widget.initialSfxEnabled;
    _musicEnabled = widget.initialMusicEnabled;
    _hapticsEnabled = widget.initialHapticsEnabled;
    _difficulty = widget.initialDifficulty;
    _language = widget.initialLanguage;
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final en = _language == AppLanguage.en;
    final maxH = MediaQuery.sizeOf(context).height * 0.86;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxH, maxWidth: 520),
        decoration: BoxDecoration(
          color: const Color(0xFF10141D),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          border: Border(
            top: BorderSide(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.75),
              width: 1.4,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tutamaç & Başlık
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFFD4AF37).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color:
                                const Color(0xFFD4AF37).withValues(alpha: 0.6),
                          ),
                        ),
                        child: const Icon(
                          Icons.settings_rounded,
                          size: 18,
                          color: Color(0xFFD4AF37),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              en ? 'SYSTEM SETTINGS' : 'AYARLAR & KONTROL',
                              style: const TextStyle(
                                fontSize: 13,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFD4AF37),
                              ),
                            ),
                            Text(
                              en
                                  ? 'Audio, language, difficulty, haptics & save backup'
                                  : 'Ses, müzik, dil, zorluk, titreşim ve kayıt yedekleme',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.2,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        tooltip: en ? 'Close' : 'Kapat',
                        onPressed: () {
                          AppHaptics.light();
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF232B3A), height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Ses, Müzik & Titreşim Kartı
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141820),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF262C3A)),
                      ),
                      child: Column(
                        children: [
                          _buildSwitchTile(
                            icon: _sfxEnabled
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            color: const Color(0xFF4ADE80),
                            title: loc.t('settings_sfx'),
                            subtitle: loc.t('settings_sfx_sub'),
                            value: _sfxEnabled,
                            onChanged: (v) async {
                              setState(() => _sfxEnabled = v);
                              await widget.onSfxChanged(v);
                            },
                          ),
                          const Divider(color: Color(0xFF232937), height: 16),
                          _buildSwitchTile(
                            icon: _musicEnabled
                                ? Icons.music_note_rounded
                                : Icons.music_off_rounded,
                            color: const Color(0xFF38BDF8),
                            title: loc.t('settings_music'),
                            subtitle: loc.t('settings_music_sub'),
                            value: _musicEnabled,
                            onChanged: (v) async {
                              setState(() => _musicEnabled = v);
                              await widget.onMusicChanged(v);
                            },
                          ),
                          const Divider(color: Color(0xFF232937), height: 16),
                          _buildSwitchTile(
                            icon: _hapticsEnabled
                                ? Icons.vibration_rounded
                                : Icons.do_not_disturb_on_outlined,
                            color: const Color(0xFFF59E0B),
                            title: en
                                ? 'Haptic Feedback (Vibration)'
                                : 'Titreşim (Haptic)',
                            subtitle: en
                                ? 'Subtle tactile pulse on buttons, cards and weekly turns'
                                : 'Buton basımları, kartlar ve hafta atlamada hafif titreşim',
                            value: _hapticsEnabled,
                            onChanged: (v) async {
                              setState(() => _hapticsEnabled = v);
                              await widget.onHapticsChanged(v);
                              if (v) {
                                AppHaptics.medium();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Dil & Oyun Zorluğu Kartı
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141820),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF262C3A)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Dil Tercihi
                          Row(
                            children: [
                              const Icon(
                                Icons.language_rounded,
                                size: 18,
                                color: Color(0xFFD4AF37),
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  loc.t('settings_language'),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0C1018),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFF2C3446),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: AppLanguage.values.map((lang) {
                                    final selected = _language == lang;
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(7),
                                      onTap: () async {
                                        AppHaptics.light();
                                        setState(() => _language = lang);
                                        await widget.onLanguageChanged(lang);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? const Color(0xFFD4AF37)
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(7),
                                        ),
                                        child: Text(
                                          lang.label,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                            color: selected
                                                ? Colors.black
                                                : Colors.white60,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                          const Divider(color: Color(0xFF232937), height: 18),
                          // Oyun Zorluğu
                          Row(
                            children: [
                              Icon(
                                _difficulty.icon,
                                size: 17,
                                color: _difficulty.accentColor,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  en ? 'Game Difficulty' : 'Oyun Zorluğu',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _difficulty.description,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Colors.white60,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Row(
                            children: GameDifficulty.values.map((item) {
                              final selected = _difficulty == item;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right:
                                        item == GameDifficulty.standard ? 8 : 0,
                                  ),
                                  child: TactileCard(
                                    onTap: () async {
                                      setState(() => _difficulty = item);
                                      await widget.onDifficultyChanged(item);
                                    },
                                    borderRadius: BorderRadius.circular(9),
                                    splashColor: item.accentColor
                                        .withValues(alpha: 0.25),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 9,
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? item.accentColor
                                                .withValues(alpha: 0.20)
                                            : const Color(0xFF0C1018),
                                        borderRadius: BorderRadius.circular(9),
                                        border: Border.all(
                                          color: selected
                                              ? item.accentColor
                                              : const Color(0xFF2C3446),
                                          width: selected ? 1.4 : 1.0,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            item.icon,
                                            size: 14,
                                            color: selected
                                                ? item.accentColor
                                                : Colors.white54,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            item.label,
                                            style: TextStyle(
                                              fontSize: 11.2,
                                              fontWeight: FontWeight.w900,
                                              color: selected
                                                  ? item.accentColor
                                                  : Colors.white60,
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
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Hikayeyi Tekrar İzle (mevcut oyunu sıfırlamaz)
                    if (widget.onReplayIntro != null) ...[
                      TactileCard(
                        onTap: () {
                          Navigator.of(context).pop();
                          widget.onReplayIntro!();
                        },
                        borderRadius: BorderRadius.circular(14),
                        splashColor:
                            const Color(0xFF2DD4BF).withValues(alpha: 0.22),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141820),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFF2DD4BF)
                                  .withValues(alpha: 0.55),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2DD4BF)
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                    color: const Color(0xFF2DD4BF)
                                        .withValues(alpha: 0.55),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.auto_stories_rounded,
                                  size: 18,
                                  color: Color(0xFF2DD4BF),
                                ),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      en
                                          ? 'Replay Intro Story'
                                          : 'Hikayeyi Tekrar İzle',
                                      style: const TextStyle(
                                        fontSize: 12.6,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF5EEAD4),
                                      ),
                                    ),
                                    Text(
                                      en
                                          ? 'Legacy of the Old Table • Current save stays untouched'
                                          : 'Altı Sıfırlık Gece • Mevcut oyun sıfırlanmaz',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10.2,
                                        color: Colors.white60,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.play_circle_outline_rounded,
                                size: 19,
                                color: Color(0xFF2DD4BF),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Kayıt Yedekleme & Kurtarma Kısayolu
                    SaveBackupSection(
                      onExportBackupCode: widget.onExportBackupCode,
                      onImportBackupCode: widget.onImportBackupCode,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: (value ? color : Colors.white38).withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: (value ? color : Colors.white24).withValues(alpha: 0.5),
            ),
          ),
          child: Icon(icon, size: 17, color: value ? color : Colors.white54),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.2,
                  color: Colors.white60,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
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
