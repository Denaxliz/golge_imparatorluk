import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/advisor_dilemma_model.dart';
import '../services/localization_service.dart';
import 'tactile_card.dart';

/// Hafta geçişinde kurmaylardan biri için tetiklenen kişisel ihanet / sadakat
/// ikilemi diyalog penceresi.
class AdvisorDilemmaDialog extends StatelessWidget {
  final AdvisorDilemmaEvent event;
  final double currentBalance;

  const AdvisorDilemmaDialog({
    super.key,
    required this.event,
    required this.currentBalance,
  });

  static Future<AdvisorDilemmaOption?> show(
    BuildContext context, {
    required AdvisorDilemmaEvent event,
    required double currentBalance,
  }) {
    AppHaptics.medium();
    return showDialog<AdvisorDilemmaOption>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AdvisorDilemmaDialog(
        event: event,
        currentBalance: currentBalance,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final en = LocalizationService.instance.isEnglish;
    final maxH = MediaQuery.sizeOf(context).height * 0.86;

    return Dialog(
      backgroundColor: const Color(0xFF10141D),
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: event.accentColor.withValues(alpha: 0.82),
          width: 1.4,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 440, maxHeight: maxH),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Üst Etiket
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4D4F).withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFFFF4D4F).withValues(alpha: 0.8),
                      ),
                    ),
                    child: Text(
                      en ? 'ADVISOR LOYALTY CRISIS' : 'KURMAY İKİLEMİ & SADAKAT',
                      style: const TextStyle(
                        fontSize: 9,
                        letterSpacing: 0.9,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFF8585),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Kurmay Portre & Başlık
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: event.accentColor.withValues(alpha: 0.85),
                        width: 1.4,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        event.imagePath,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (_, _, _) => Container(
                          color: event.accentColor.withValues(alpha: 0.16),
                          child: Icon(
                            event.fallbackIcon,
                            color: event.accentColor,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.advisorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          event.advisorRoleTitle,
                          style: TextStyle(
                            fontSize: 10.8,
                            fontWeight: FontWeight.w700,
                            color: event.accentColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${en ? "Cash" : "Kasa"}: ${MoneyFormatter.formatTl(currentBalance)}',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Olay Metni
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF151A26),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF283145)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.headline,
                      style: const TextStyle(
                        fontSize: 13.2,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFF3E5AB),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      event.description,
                      style: const TextStyle(
                        fontSize: 11.6,
                        color: Colors.white70,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 3 Karar Seçeneği
              for (int i = 0; i < event.options.length; i++) ...[
                _buildOptionCard(context, event.options[i]),
                if (i < event.options.length - 1) const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard(BuildContext context, AdvisorDilemmaOption opt) {
    final canAfford =
        opt.balanceDelta >= 0 || currentBalance >= opt.balanceDelta.abs();

    return TactileCard(
      onTap: canAfford ? () => Navigator.of(context).pop(opt) : null,
      mediumHaptic: true,
      borderRadius: BorderRadius.circular(12),
      splashColor: opt.accentColor.withValues(alpha: 0.25),
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: canAfford
              ? opt.accentColor.withValues(alpha: 0.11)
              : const Color(0xFF131720),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: canAfford
                ? opt.accentColor.withValues(alpha: 0.72)
                : const Color(0xFF252C3A),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    opt.label,
                    style: TextStyle(
                      fontSize: 12.2,
                      fontWeight: FontWeight.w900,
                      color: canAfford ? Colors.white : Colors.white38,
                    ),
                  ),
                ),
                Icon(
                  canAfford
                      ? Icons.chevron_right_rounded
                      : Icons.lock_outline_rounded,
                  size: 16,
                  color: canAfford ? opt.accentColor : Colors.white24,
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              opt.effectSummary,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: canAfford ? opt.accentColor : Colors.white30,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
