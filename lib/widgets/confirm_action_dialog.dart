import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import 'tactile_card.dart';

/// Yanlışlıkla dokunup satın alma/satma yapılmasını önleyen, koyu noir temalı
/// ortak "İşlem Onay Penceresi" (Confirmation Dialog).
///
/// Kullanıcı `Onayla` butonuna basarsa `true`, `Vazgeç` veya dışarı tıklarsa
/// `false` döner.
Future<bool> showConfirmActionDialog(
  BuildContext context, {
  required String title,
  required String message,
  required double amountDelta,
  required double currentBalance,
  String? weeklyImpact,
  String confirmLabel = 'Onayla',
  String cancelLabel = 'Vazgeç',
  Color accentColor = const Color(0xFFD4AF37),
  IconData icon = Icons.help_outline_rounded,
}) async {
  final isExpense = amountDelta < 0;
  final afterBalance = currentBalance + amountDelta;
  final deltaColor =
      isExpense ? const Color(0xFFFF6B6B) : const Color(0xFF4ADE80);
  final deltaText = amountDelta == 0
      ? '0 TL'
      : '${isExpense ? "-" : "+"}${MoneyFormatter.formatTl(amountDelta.abs())}';

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      backgroundColor: const Color(0xFF111520),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: accentColor.withValues(alpha: 0.72),
          width: 1.3,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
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
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Icon(icon, size: 19, color: accentColor),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFF3E5AB),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),

              // Açıklama
              Text(
                message,
                style: const TextStyle(
                  fontSize: 12.6,
                  height: 1.4,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 13),

              // Finansal Özet Kartı
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C1018),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: const Color(0xFF262E40)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'İşlem Tutarı',
                            style: TextStyle(
                              fontSize: 11.2,
                              color: Colors.white60,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              deltaText,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: deltaColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 7),
                      child: Divider(color: Color(0xFF202736), height: 1),
                    ),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'İşlem Sonrası Kalan',
                            style: TextStyle(
                              fontSize: 11.2,
                              color: Colors.white60,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              MoneyFormatter.formatTl(
                                afterBalance.isFinite ? afterBalance : 0.0,
                              ),
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12.6,
                                fontWeight: FontWeight.w900,
                                color: afterBalance < 0
                                    ? const Color(0xFFFF4D4F)
                                    : const Color(0xFF4ADE80),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (weeklyImpact != null && weeklyImpact.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 7),
                        child: Divider(color: Color(0xFF202736), height: 1),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.trending_up_rounded,
                            size: 13.5,
                            color: accentColor,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              weeklyImpact,
                              style: TextStyle(
                                fontSize: 10.6,
                                fontWeight: FontWeight.w700,
                                color: accentColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 15),

              // Butonlar: Vazgeç / Onayla
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Color(0xFF333C52)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        onPressed: () {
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
                          backgroundColor: accentColor,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        onPressed: () {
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
