import 'package:material_ui/material_ui.dart';

/// Profil ekranında ses efektleri ve arka plan atmosfer müziği
/// tercihlerini yöneten modüler Ayarlar bileşeni.
class SettingsSection extends StatelessWidget {
  final bool sfxEnabled;
  final bool musicEnabled;
  final ValueChanged<bool> onSfxChanged;
  final ValueChanged<bool> onMusicChanged;

  const SettingsSection({
    super.key,
    required this.sfxEnabled,
    required this.musicEnabled,
    required this.onSfxChanged,
    required this.onMusicChanged,
  });

  @override
  Widget build(BuildContext context) {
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
          const Text(
            'AYARLAR & SES',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.1,
              color: Color(0xFFD4AF37),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tercihleriniz otomatik olarak kaydedilir ve bir sonraki açılışta korunur.',
            style: TextStyle(fontSize: 11, color: Colors.white54, height: 1.35),
          ),
          const SizedBox(height: 12),
          _buildSwitchRow(
            icon: sfxEnabled
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded,
            accentColor: const Color(0xFF4ADE80),
            title: 'Ses Efektleri',
            subtitle: 'Mülk alımı, yükseltme, hafta geçişi ve uyarı sesleri',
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
            title: 'Müzik / Atmosfer',
            subtitle: 'Arka plan gerilim ve karanlık atmosfer müziği',
            value: musicEnabled,
            onChanged: onMusicChanged,
          ),
        ],
      ),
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
          onChanged: onChanged,
        ),
      ],
    );
  }
}
