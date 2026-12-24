import 'package:material_ui/material_ui.dart';
import '../services/localization_service.dart';

/// Yeni başlayan oyuncular için İlk 3 Hafta boyunca gösterilen,
/// tek satırlık kompakt özet çipi. Tıklandığında detayını açılır pencerede sunar.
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

  ({
    String title,
    String message,
    String actionLabel,
    IconData icon,
    Color accent,
  }) _specForWeek(LocalizationService loc) {
    switch (week) {
      case 1:
        return (
          title: loc.t('onb_w1_title'),
          message: loc.t('onb_w1_msg'),
          actionLabel: loc.t('onb_w1_btn'),
          icon: Icons.flag_circle_rounded,
          accent: const Color(0xFFD4AF37),
        );
      case 2:
        return (
          title: loc.t('onb_w2_title'),
          message: loc.t('onb_w2_msg'),
          actionLabel: loc.t('onb_w2_btn'),
          icon: Icons.balance_rounded,
          accent: const Color(0xFF38BDF8),
        );
      default:
        return (
          title: loc.t('onb_w3_title'),
          message: loc.t('onb_w3_msg'),
          actionLabel: loc.t('onb_w3_btn'),
          icon: Icons.gavel_rounded,
          accent: const Color(0xFFF59E0B),
        );
    }
  }

  void _openDetailSheet(BuildContext context) {
    final loc = LocalizationService.instance;
    final spec = _specForWeek(loc);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF10141D),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        side: BorderSide(color: spec.accent.withValues(alpha: 0.7), width: 1.1),
      ),
      builder: (sheetCtx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(spec.icon, size: 20, color: spec.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      spec.title,
                      style: TextStyle(
                        fontSize: 12.5,
                        letterSpacing: 0.9,
                        fontWeight: FontWeight.w900,
                        color: spec.accent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                spec.message,
                style: const TextStyle(
                  fontSize: 12.8,
                  color: Colors.white70,
                  height: 1.45,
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        onDismiss();
                      },
                      child: Text(loc.t('onb_sheet_dismiss')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: spec.accent,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        if (week == 3) {
                          onDismiss();
                        } else {
                          onQuickAction();
                        }
                      },
                      child: Text(
                        spec.actionLabel,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (week < 1 || week > 3) return const SizedBox.shrink();
    final loc = LocalizationService.instance;
    final spec = _specForWeek(loc);

    return Container(
      height: 27,
      margin: const EdgeInsets.fromLTRB(12, 3, 12, 1),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            spec.accent.withValues(alpha: 0.16),
            const Color(0xFF141824),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: spec.accent.withValues(alpha: 0.58)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () => _openDetailSheet(context),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Icon(spec.icon, size: 13.5, color: spec.accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    spec.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.2,
                      letterSpacing: 0.7,
                      fontWeight: FontWeight.w900,
                      color: spec.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  loc.t('onb_chip_detail'),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: spec.accent.withValues(alpha: 0.9),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 14,
                  color: spec.accent,
                ),
                const SizedBox(width: 2),
                InkWell(
                  onTap: onDismiss,
                  borderRadius: BorderRadius.circular(10),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      size: 13,
                      color: Colors.white54,
                    ),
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
