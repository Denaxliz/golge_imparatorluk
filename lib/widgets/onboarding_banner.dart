import 'package:material_ui/material_ui.dart';

/// Yeni başlayan oyuncular için İlk 3 Hafta boyunca gösterilen,
/// metinle boğmayan, tek tıkla kapatılabilir hafif yönlendirme kartı.
class OnboardingBanner extends StatelessWidget {
  final int week;
  final VoidCallback onDismiss;
  final VoidCallback onQuickAction;

  const OnboardingBanner({
    super.key,
    required this.week,
    required this.onDismiss,
    required this.onQuickAction,
  });

  @override
  Widget build(BuildContext context) {
    if (week < 1 || week > 3) return const SizedBox.shrink();

    final String title;
    final String message;
    final String actionLabel;
    final IconData icon;
    final Color accent;

    switch (week) {
      case 1:
        title = '1. HAFTA REHBERİ • İLK ADIM';
        message =
            'Haritadan ilk mülkünü alarak düzenli gelir kur veya Ağ > Kurmaylar\'dan bir sağ kol incele.';
        actionLabel = 'Kurmaylar';
        icon = Icons.flag_circle_rounded;
        accent = const Color(0xFFD4AF37);
        break;
      case 2:
        title = '2. HAFTA REHBERİ • DENGE';
        message =
            'Haritadaki mülk gelirini Piyasa al-sat fırsatları ve Ağ bağlantılarıyla dengele; her hamle AP harcar.';
        actionLabel = 'Piyasaya Git';
        icon = Icons.balance_rounded;
        accent = const Color(0xFF38BDF8);
        break;
      default:
        title = '3. HAFTA REHBERİ • RADAR & MÜZAYEDE';
        message =
            'Radar %100 olursa Cezaevine düşersin! Hafta 4\'te Gölge Müzayede açılacak, Hafta 8\'de Seçim var.';
        actionLabel = 'Anladım';
        icon = Icons.gavel_rounded;
        accent = const Color(0xFFF59E0B);
        break;
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 6, 14, 2),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: 0.16),
            const Color(0xFF141824),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w900,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Colors.white70,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            height: 26,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: accent,
                side: BorderSide(color: accent.withValues(alpha: 0.7)),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              onPressed: week == 3 ? onDismiss : onQuickAction,
              child: Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: 9.8,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 2),
          InkWell(
            onTap: onDismiss,
            borderRadius: BorderRadius.circular(12),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(
                Icons.close_rounded,
                size: 15,
                color: Colors.white54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
