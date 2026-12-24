import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/legacy_model.dart';
import 'dialog_cover_banner.dart';

/// "İmparatorluğu Devret / Miras (Yeni Nesil)" sinematik onay penceresi.
class LegacyDialog extends StatelessWidget {
  final LegacyModel currentLegacy;
  final LegacyModel nextGeneration;

  const LegacyDialog({
    super.key,
    required this.currentLegacy,
    required this.nextGeneration,
  });

  static Future<bool> show(
    BuildContext context, {
    required LegacyModel currentLegacy,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => LegacyDialog(
        currentLegacy: currentLegacy,
        nextGeneration: currentLegacy.nextGeneration(),
      ),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF121620),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.85),
          width: 1.5,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DialogCoverBanner(
                imagePath: FeatureCoverAssets.legacy,
                badgeText: 'MİRAS & VASİYET',
                rightBadgeText: nextGeneration.generationLabel.toUpperCase(),
                title: 'İmparatorluğu Devret',
                subtitle:
                    'Kalıcı New Game+ miras bonuslarıyla yeni nesil başlat',
                accentColor: const Color(0xFFD4AF37),
                fallbackIcon: Icons.auto_awesome_rounded,
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161B28),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'YENİ NESİL KAZANIMLARI (${nextGeneration.generationLabel})',
                            style: const TextStyle(
                              fontSize: 9.5,
                              letterSpacing: 1.0,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFD4AF37),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _bonusLine(
                            Icons.hub_rounded,
                            '+%${(nextGeneration.legacyNetworkBonus * 100).round()} Kalıcı Başlangıç Gölge Ağı',
                          ),
                          const SizedBox(height: 5),
                          _bonusLine(
                            Icons.payments_outlined,
                            '+${MoneyFormatter.formatTl(nextGeneration.legacyCashBonus)} Miras Başlangıç Fonu',
                          ),
                          if (nextGeneration.legacyStartApBonus > 0) ...[
                            const SizedBox(height: 5),
                            _bonusLine(
                              Icons.bolt_rounded,
                              '+${nextGeneration.legacyStartApBonus} Başlangıç Aksiyon Puanı (AP)',
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Mevcut imparatorluk kayıtları yeni nesle devredilir; hesap geneli VIP, Gölge Coin ve Miras bonusların korunur.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: Colors.white60,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white70,
                              side: const BorderSide(color: Color(0xFF333C4F)),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('Vazgeç'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD4AF37),
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pop(true),
                            icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                            label: const Text(
                              'Devret & Başla',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ],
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

  Widget _bonusLine(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF4ADE80)),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
