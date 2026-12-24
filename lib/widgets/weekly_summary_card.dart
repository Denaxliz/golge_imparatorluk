import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../services/weekly_simulation_service.dart';

/// Haftalık Simülasyon Döngüsü özetini kompakt 4 satırda sunan kart:
/// 1. Net Nakit Değişimi (Gelirler - Burs/Bakım Giderleri)
/// 2. Belediye & Emniyet Katkısı
/// 3. Radar & İtibar Değişimi (+ Dinamik Unvan)
/// 4. Haftanın Öne Çıkan Olayı
class WeeklySummaryCard extends StatelessWidget {
  final WeeklySimulationReport report;

  const WeeklySummaryCard({
    super.key,
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    final isNetPos = report.netCashChange >= 0;
    final radarPct = (report.estimatedRadarDelta * 100).round();
    final isRadarBetter = report.estimatedRadarDelta <= 0;
    final alignment = report.updatedAlignment;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF131823),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: report.highRadarWarningTriggered
              ? const Color(0xFFFF4D4F).withValues(alpha: 0.78)
              : const Color(0xFF2DD4BF).withValues(alpha: 0.48),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.sync_rounded,
                size: 13,
                color: Color(0xFF2DD4BF),
              ),
              const SizedBox(width: 5),
              const Expanded(
                child: Text(
                  'HAFTALIK SİMÜLASYON ÖZETİ',
                  style: TextStyle(
                    fontSize: 9.5,
                    letterSpacing: 1.0,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2DD4BF),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: alignment.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: alignment.color.withValues(alpha: 0.6),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  alignment.title,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    color: alignment.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 1. Net Nakit Değişimi (Gelirler - Burs/Bakım)
          _summaryRow(
            icon: Icons.payments_rounded,
            iconColor:
                isNetPos ? const Color(0xFF4ADE80) : const Color(0xFFFF6B6B),
            label: 'Net Nakit Değişimi',
            value:
                '${isNetPos ? '+' : ''}${MoneyFormatter.formatTl(report.netCashChange)}',
            subDetail: report.scholarshipExpense > 0
                ? 'Burs: -${MoneyFormatter.formatTl(report.scholarshipExpense)} • Diğer Bakım: -${MoneyFormatter.formatTl(report.totalOtherUpkeep)}'
                : 'Gelir: +${MoneyFormatter.formatTl(report.totalWeeklyIncome)}',
            valueColor:
                isNetPos ? const Color(0xFF4ADE80) : const Color(0xFFFF6B6B),
          ),
          const SizedBox(height: 6),

          // 2. Belediye & Emniyet Katkısı
          _summaryRow(
            icon: Icons.location_city_rounded,
            iconColor: const Color(0xFFD4AF37),
            label: 'Belediye & Emniyet',
            value: report.municipalityBonusIncome > 0
                ? 'İmar +${MoneyFormatter.formatTl(report.municipalityBonusIncome)}'
                : 'Emniyet ${report.policeRelationAfter}/100',
            subDetail:
                '${report.zoningBoostedRegionsCount} İmar Bölgesi • Emniyet ${report.policeRelationAfter}/100${report.policeRaidShieldActive ? " (Kalkan Aktif)" : ""}',
            valueColor: const Color(0xFFD4AF37),
          ),
          const SizedBox(height: 6),

          // 3. Radar & İtibar Değişimi
          _summaryRow(
            icon: Icons.radar_rounded,
            iconColor: isRadarBetter
                ? const Color(0xFF38BDF8)
                : const Color(0xFFFF6B6B),
            label: 'Radar & İtibar',
            value:
                'Radar ${radarPct > 0 ? '+' : ''}%$radarPct • İtibar +${report.reputationGain}',
            subDetail: report.publicWorksRadarDrop > 0
                ? 'Hayır Eserleri: -%${(report.publicWorksRadarDrop * 100).toStringAsFixed(1)} Radar • Sadakat +%${(report.loyaltyGain * 100).toStringAsFixed(1)}'
                : 'Sadakat +%${(report.loyaltyGain * 100).toStringAsFixed(1)} • Yol: ${alignment.title}',
            valueColor: isRadarBetter
                ? const Color(0xFF38BDF8)
                : const Color(0xFFFF6B6B),
          ),
          if (report.bankSummaryNote != null) ...[
            const SizedBox(height: 6),
            _summaryRow(
              icon: Icons.account_balance_rounded,
              iconColor: const Color(0xFFD4AF37),
              label: 'Banka • Vadeli & Fon',
              value: (report.bankMaturedPayout + report.bankFundReturn - report.bankLoanPayment) >= 0
                  ? '+${MoneyFormatter.formatTl(report.bankMaturedPayout + report.bankFundReturn - report.bankLoanPayment)}'
                  : '-${MoneyFormatter.formatTl((report.bankMaturedPayout + report.bankFundReturn - report.bankLoanPayment).abs())}',
              subDetail: report.bankSummaryNote!,
              valueColor: (report.bankMaturedPayout + report.bankFundReturn - report.bankLoanPayment) >= 0
                  ? const Color(0xFF4ADE80)
                  : const Color(0xFFFF6B6B),
            ),
          ],
          const SizedBox(height: 8),

          // 4. Haftanın Öne Çıkan Olayı
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: report.highRadarWarningTriggered
                  ? const Color(0xFF281216)
                  : const Color(0xFF0E131D),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: report.highRadarWarningTriggered
                    ? const Color(0xFFFF4D4F).withValues(alpha: 0.7)
                    : const Color(0xFF283144),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ÖNE ÇIKAN: ${report.featuredEventTitle}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: report.highRadarWarningTriggered
                        ? const Color(0xFFFF6B6B)
                        : const Color(0xFFF3E5AB),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  report.featuredEventDetail,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white70,
                    height: 1.32,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required String subDetail,
    required Color valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 14, color: iconColor),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.2,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    value,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: valueColor,
                    ),
                  ),
                ],
              ),
              Text(
                subDetail,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9.2,
                  color: Colors.white54,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
