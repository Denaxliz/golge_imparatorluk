import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';

/// Cezaevindeyken oyuncunun yapabileceği yeraltı etkileşimleri.
enum PrisonActionType {
  meetMobster,
  meetStockFraudster,
  payBailEarlyRelease,
  serveOneWeek,
}

/// Radar %100 olduğunda doğrudan Game Over yerine oyuncunun 3-5 haftalığına
/// düştüğü Cezaevi & Yeraltı İtibar ekranı/katmanı.
class PrisonOverlay extends StatelessWidget {
  final int weeksLeft;
  final double currentBalance;
  final double bailCost;
  final bool hasLegalMoleAdvisor;
  final bool prisonActionUsedThisWeek;
  final int hiredAdvisorsCount;
  final void Function(PrisonActionType action) onAction;

  const PrisonOverlay({
    super.key,
    required this.weeksLeft,
    required this.currentBalance,
    required this.bailCost,
    required this.hasLegalMoleAdvisor,
    required this.prisonActionUsedThisWeek,
    required this.hiredAdvisorsCount,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final canPayBail = currentBalance >= bailCost;

    return Container(
      color: const Color(0xFF0A0C12),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF131620),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFFF4D4F).withValues(alpha: 0.78),
                  width: 1.6,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF4D4F).withValues(alpha: 0.18),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF4D4F).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: const Color(0xFFFF4D4F).withValues(alpha: 0.7),
                          ),
                        ),
                        child: const Icon(
                          Icons.lock_person_rounded,
                          size: 24,
                          color: Color(0xFFFF4D4F),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CEZAEVİ • YERALTI İTİBARI',
                              style: TextStyle(
                                fontSize: 12.5,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFFF6B6B),
                              ),
                            ),
                            Text(
                              'Tahliyeye Kalan Süre: $weeksLeft Hafta',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E121B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF273044)),
                    ),
                    child: Text(
                      hiredAdvisorsCount > 0
                          ? 'Devlet Radarı %100\'e ulaştı ve tutuklandın! Neyse ki dışarıdaki $hiredAdvisorsCount kurmayın işlerini %50 verimle yürütmeye devam ediyor.'
                          : 'Devlet Radarı %100\'e ulaştı ve tutuklandın! İşlerin dışarıda %50 verimle sürüyor. İçerideki bağlantıları kullan veya kefaletle erken çık.',
                      style: const TextStyle(
                        fontSize: 11.8,
                        height: 1.45,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'KOĞUŞ BAĞLANTILARI (HAFTADA 1):',
                    style: TextStyle(
                      fontSize: 9.5,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.bold,
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Eski Kabadayı
                  _prisonActionCard(
                    title: 'Eski Kabadayı ile Bağlantı Kur',
                    subtitle: 'Koğuştaki yeraltı itibarını güçlendirir • Gölge Ağı +%5',
                    icon: Icons.groups_rounded,
                    color: const Color(0xFFD4AF37),
                    enabled: !prisonActionUsedThisWeek,
                    buttonText:
                        prisonActionUsedThisWeek ? 'Bu Hafta Yapıldı' : 'Görüş',
                    onTap: () => onAction(PrisonActionType.meetMobster),
                  ),
                  const SizedBox(height: 8),

                  // Borsa Dolandırıcısı
                  _prisonActionCard(
                    title: 'Borsa Dolandırıcısı ile Görüş',
                    subtitle: 'İçeriden dosya ve tüyo al • +1 Şantaj Dosyası & +400 TL',
                    icon: Icons.folder_special_rounded,
                    color: const Color(0xFF38BDF8),
                    enabled: !prisonActionUsedThisWeek,
                    buttonText:
                        prisonActionUsedThisWeek ? 'Bu Hafta Yapıldı' : 'Görüş',
                    onTap: () => onAction(PrisonActionType.meetStockFraudster),
                  ),
                  const SizedBox(height: 12),

                  // Kefalet / Köstebekle Erken Tahliye
                  SizedBox(
                    height: 38,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF4ADE80),
                        side: BorderSide(
                          color: canPayBail
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFF2B3244),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: canPayBail
                          ? () => onAction(PrisonActionType.payBailEarlyRelease)
                          : null,
                      icon: const Icon(Icons.key_rounded, size: 16),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          hasLegalMoleAdvisor
                              ? 'Köstebek & Kefaletle Erken Çık (-%35) • ${MoneyFormatter.formatTl(bailCost)}'
                              : 'Kefaletle Erken Tahliye Ol • ${MoneyFormatter.formatTl(bailCost)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 9),

                  // 1 Hafta Yat
                  SizedBox(
                    height: 40,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => onAction(PrisonActionType.serveOneWeek),
                      icon: const Icon(Icons.fast_forward_rounded, size: 18),
                      label: Text(
                        weeksLeft <= 1
                            ? 'SON HAFTAYI TAMAMLA & TAHLİYE OL >>'
                            : '1 HAFTA YAT (KALAN: ${weeksLeft - 1} HF) >>',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _prisonActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool enabled,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF171C28),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: enabled ? color.withValues(alpha: 0.6) : const Color(0xFF283042),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: enabled ? color : Colors.white38),
          const SizedBox(width: 9),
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
                  style: const TextStyle(fontSize: 10, color: Colors.white60),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 30,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: enabled ? color : const Color(0xFF252C3A),
                foregroundColor: enabled ? Colors.black : Colors.white38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              onPressed: enabled ? onTap : null,
              child: Text(
                buttonText,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
