import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import 'tactile_card.dart';

/// Tek dokunuşla yanlışlıkla para, AP veya riskli hamle yapılmasını önleyen,
/// koyu lacivert-altın temalı ortak "Emin misiniz?" onay penceresi.
///
/// Kullanıcı `Onayla` butonuna basarsa `true`, `Vazgeç` veya dışarı tıklarsa
/// `false` döner.
Future<bool> showActionConfirmDialog(
  BuildContext context, {
  required String title,
  required String description,
  double costTl = 0.0,
  int costAp = 0,
  String? effectSummary,
  double? radarIncrease, // Örn. 0.08 => "Radar +%8"
  bool isDanger = false,
  String confirmLabel = 'Onayla',
  String cancelLabel = 'Vazgeç',
}) async {
  final accent = isDanger ? const Color(0xFFFF4D4F) : const Color(0xFFD4AF37);
  final hasCost = costTl > 0 || costAp > 0;

  bool hasResponded = false;

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      backgroundColor: const Color(0xFF0F1420),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: accent.withValues(alpha: 0.78),
          width: 1.35,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 390),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Başlık
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Icon(
                      isDanger
                          ? Icons.warning_amber_rounded
                          : Icons.shield_outlined,
                      size: 18,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: isDanger
                            ? const Color(0xFFFFA8A8)
                            : const Color(0xFFF3E5AB),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 12.2,
                  height: 1.4,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 12),

              // Maliyet & Etki Özeti
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0E16),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF262F42)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasCost)
                      Wrap(
                        spacing: 7,
                        runSpacing: 5,
                        children: [
                          if (costTl > 0)
                            _chip(
                              '-${MoneyFormatter.formatTl(costTl)}',
                              const Color(0xFFFF6B6B),
                              Icons.payments_outlined,
                            ),
                          if (costAp > 0)
                            _chip(
                              '-$costAp AP',
                              const Color(0xFF38BDF8),
                              Icons.bolt_rounded,
                            ),
                        ],
                      ),
                    if (radarIncrease != null && radarIncrease > 0) ...[
                      if (hasCost) const SizedBox(height: 7),
                      Text(
                        '⚠️ Radar +%${(radarIncrease * 100).round()} artacak',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFFF8585),
                        ),
                      ),
                    ],
                    if (effectSummary != null && effectSummary.isNotEmpty) ...[
                      if (hasCost ||
                          (radarIncrease != null && radarIncrease > 0))
                        const SizedBox(height: 6),
                      Text(
                        effectSummary,
                        style: const TextStyle(
                          fontSize: 10.8,
                          height: 1.35,
                          color: Color(0xFF86EFAC),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Butonlar: Vazgeç / Onayla
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          backgroundColor: const Color(0xFF141926),
                          side: const BorderSide(color: Color(0xFF313A4F)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        onPressed: () {
                          if (hasResponded) return;
                          hasResponded = true;
                          AppHaptics.light();
                          Navigator.of(ctx).pop(false);
                        },
                        child: Text(
                          cancelLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor:
                              isDanger ? Colors.white : Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        onPressed: () {
                          if (hasResponded) return;
                          hasResponded = true;
                          AppHaptics.medium();
                          Navigator.of(ctx).pop(true);
                        },
                        child: Text(
                          confirmLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return result == true;
}

Widget _chip(String text, Color color, IconData icon) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: color.withValues(alpha: 0.55)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 10.6,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    ),
  );
}
