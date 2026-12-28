import 'package:material_ui/material_ui.dart';
import '../services/perk_service.dart';
import 'tactile_card.dart';
import '../services/rank_service.dart';

/// Oyuncu yeni bir rütbeye yükseldiğinde 2 kalıcı yetenekten birini
/// seçmesini sağlayan şık seçim penceresi.
class PerkSelectionDialog extends StatelessWidget {
  final RankInfo newRank;
  final List<PerkInfo> choices;

  const PerkSelectionDialog({
    super.key,
    required this.newRank,
    required this.choices,
  });

  static Future<PlayerPerk?> show(
    BuildContext context, {
    required RankInfo newRank,
    required List<PerkInfo> choices,
  }) {
    return showDialog<PlayerPerk>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PerkSelectionDialog(
        newRank: newRank,
        choices: choices,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF121620),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: newRank.color.withValues(alpha: 0.8),
          width: 1.5,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: newRank.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(newRank.icon, size: 22, color: newRank.color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'YENİ RÜTBE: ${newRank.title.toUpperCase()}',
                          style: TextStyle(
                            fontSize: 11.5,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w900,
                            color: newRank.color,
                          ),
                        ),
                        const Text(
                          'Kalıcı Bir Yetenek (Perk) Seç',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Seçtiğin yetenek oyun boyunca kalıcı olarak aktif kalır ve Profil ekranında görünür.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.white60,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              for (int i = 0; i < choices.length; i++) ...[
                _buildPerkChoiceCard(context, choices[i]),
                if (i < choices.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPerkChoiceCard(BuildContext context, PerkInfo info) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          AppHaptics.heavy();
          Navigator.of(context).pop(info.perk);
        },
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFF171C27),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: info.color.withValues(alpha: 0.65),
              width: 1.3,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: info.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(info.icon, size: 22, color: info.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            info.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: info.color.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            info.shortEffect,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              color: info.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      info.description,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Colors.white70,
                        height: 1.35,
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
