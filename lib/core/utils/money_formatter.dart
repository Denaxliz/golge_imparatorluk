/// 1 Oyun TL = 1.000.000 Gerçek TL
/// 1 Kuruş = 10.000 Gerçek TL
/// 1 Pul = 100 Gerçek TL (0,0001 Oyun TL)
class MoneyFormatter {
  static String format(double amount) {
    if (amount >= 1.0) {
      final parts = amount.toStringAsFixed(2).split('.');
      final intPart = parts[0].replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]}.',
      );
      return '$intPart,${parts[1]} TL';
    } else if (amount >= 0.01) {
      final kurus = amount * 100;
      return '${kurus.toStringAsFixed(2).replaceAll('.', ',')} Kuruş';
    } else {
      final pul = amount * 10000;
      return '${pul.toStringAsFixed(2).replaceAll('.', ',')} Pul';
    }
  }

  /// Tüm emtia ve borsa fiyatlarını tutarlı biçimde yalnızca TL cinsinden biçimlendirir.
  static String formatTl(double amount) {
    final isNegative = amount < 0;
    final absVal = amount.abs();
    final decimals = (absVal > 0 && absVal < 0.10) ? 4 : 2;
    final parts = absVal.toStringAsFixed(decimals).split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    final sign = isNegative ? '-' : '';
    return '$sign$intPart,${parts[1]} TL';
  }
}