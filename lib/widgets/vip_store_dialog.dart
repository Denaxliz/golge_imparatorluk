import 'package:material_ui/material_ui.dart';

/// Aylık takvim bazlı VIP / Reklamsız Destekçi Paketi penceresi.
///
/// NOT: İleride gerçek mağaza ödeme akışı (mobil için `in_app_purchase`,
/// web için Shopier / itch.io lisans anahtarı doğrulaması) bu penceredeki
/// "Aylık VIP Aktifleştir" butonuna bağlanacaktır.
class VipStoreDialog extends StatelessWidget {
  final bool isVip;
  final int dailyAdRewardCount;
  final int remainingDays;
  final String? expiryDateText;

  const VipStoreDialog({
    super.key,
    required this.isVip,
    required this.dailyAdRewardCount,
    this.remainingDays = 0,
    this.expiryDateText,
  });

  /// Kullanıcı VIP durumunu değiştirdiyse yeni `bool` değerini, kapattıysa `null` döner.
  static Future<bool?> show(
    BuildContext context, {
    required bool isVip,
    required int dailyAdRewardCount,
    int remainingDays = 0,
    String? expiryDateText,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => VipStoreDialog(
        isVip: isVip,
        dailyAdRewardCount: dailyAdRewardCount,
        remainingDays: remainingDays,
        expiryDateText: expiryDateText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF11141E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.8),
          width: 1.6,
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
              // Üst Başlık
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.75),
                      ),
                    ),
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      size: 22,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'AYLIK VIP ÜYELİK',
                          style: TextStyle(
                            fontSize: 13,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                        Text(
                          isVip
                              ? 'Aktif Durum: Aylık VIP Üye • Reklamsız Deneyim'
                              : 'Aylık VIP Üyelik • Reklamsız & Altın Tema',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: isVip
                                ? const Color(0xFF4ADE80)
                                : Colors.white60,
                            fontWeight:
                                isVip ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (isVip
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFD4AF37))
                          .withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: (isVip
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFFD4AF37))
                            .withValues(alpha: 0.7),
                      ),
                    ),
                    child: Text(
                      isVip ? 'AKTİF' : 'STANDART',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: isVip
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFFD4AF37),
                      ),
                    ),
                  ),
                ],
              ),
              if (isVip) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF12261F),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF4ADE80).withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            size: 16,
                            color: Color(0xFF4ADE80),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Kalan Süre: $remainingDays gün',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF86EFAC),
                            ),
                          ),
                        ],
                      ),
                      if (expiryDateText != null && expiryDateText!.isNotEmpty)
                        Text(
                          'Bitiş: $expiryDateText',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10.2,
                            color: Colors.white70,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // Avantaj Listesi
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF161B27),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF283145)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AYLIK VIP AVANTAJLARI',
                      style: TextStyle(
                        fontSize: 9.5,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.bold,
                        color: Colors.white54,
                      ),
                    ),
                    const SizedBox(height: 9),
                    _perkRow(
                      Icons.flash_on_rounded,
                      'Beklemeden Anlık Ödüller',
                      '+1 AP ve Kriz Acil Kalkanı video beklemeden anında aktif olur.',
                    ),
                    const SizedBox(height: 8),
                    _perkRow(
                      Icons.badge_outlined,
                      '+1 Ek Ücretsiz İsim/Mahlas Değişikliği',
                      'Standart ayda 1 hak yerine VIP ile ayda 2 ücretsiz kimlik değişikliği hakkı.',
                    ),
                    const SizedBox(height: 8),
                    _perkRow(
                      Icons.verified_rounded,
                      'Tüm Kayıt Slotlarında VIP Rozeti',
                      'Üst durum panelinde ve Profil ekranında altın VIP rozeti.',
                    ),
                    const SizedBox(height: 8),
                    _perkRow(
                      Icons.auto_awesome_rounded,
                      'Özel Altın Çerçeve & Tema Vurgusu',
                      'Profil avatarı ve üst panelde prestijli altın parlama vurgusu.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Günlük Ödül İstatistiği + Entegrasyon Notu
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF131722),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: const Color(0xFF242B3B)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Bugün Kullanılan Ödül Hakkı:',
                          style: TextStyle(fontSize: 10.5, color: Colors.white60),
                        ),
                        Text(
                          '$dailyAdRewardCount kez',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF38BDF8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Not: Gerçek mağaza ödeme akışı (in_app_purchase / Shopier / itch.io anahtarı) yayın sürümünde bu alana bağlanacaktır.',
                      style: TextStyle(
                        fontSize: 9.5,
                        color: Colors.white38,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Test Modu Butonları
              if (!isVip)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  icon: const Icon(Icons.workspace_premium_rounded, size: 17),
                  label: const Text(
                    'AYLIK VIP AKTİFLEŞTİR / YENİLE',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                )
              else
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFF6B6B),
                    side: BorderSide(
                      color: const Color(0xFFFF4D4F).withValues(alpha: 0.7),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(false),
                  icon: const Icon(Icons.restart_alt_rounded, size: 16),
                  label: const Text(
                    'VIP SIFIRLA (TEST MODU)',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(null),
                child: const Text(
                  'Kapat',
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _perkRow(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: const Color(0xFFD4AF37)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: Colors.white60,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
