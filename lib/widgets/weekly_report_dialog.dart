import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/rival_move_model.dart';
import '../services/economy_cycle_service.dart';
import '../services/synergy_service.dart';

/// Haftalık İstihbarat Raporu penceresine aktarılan özet veriler.
class WeeklyReportSummary {
  final int currentWeek;
  final int nextWeek;
  final double expectedIncome;
  final double synergyBonusIncome;
  final List<ActiveSynergyResult> activeSynergies;
  final double expectedUpkeep;
  final double expectedLoanInstallment;
  final String? activeLoanTitle;
  final EconomicCycleInfo? economicCycle;
  final int silentPropertiesCount;
  final double silentRadarReduction;
  final double currentBalance;
  final double currentRadar;
  final double currentShadowNetwork;
  final double currentInflation;
  final int ownedPropertiesCount;
  final int upgradedPropertiesCount;
  final String activeCrisisSource;
  final String activeCrisisTitle;
  final bool isAuditNextWeek;
  final double auditRequiredNetwork;
  final String topAssetName;
  final double topAssetChangePercent;
  final String bottomAssetName;
  final double bottomAssetChangePercent;
  final double totalPortfolioValue;
  final RivalMoveModel rivalMove;
  final String? partyReportTitle;
  final String? partyReportDetail;

  const WeeklyReportSummary({
    required this.currentWeek,
    required this.nextWeek,
    required this.expectedIncome,
    this.synergyBonusIncome = 0.0,
    this.activeSynergies = const [],
    required this.expectedUpkeep,
    this.expectedLoanInstallment = 0.0,
    this.activeLoanTitle,
    this.economicCycle,
    this.silentPropertiesCount = 0,
    this.silentRadarReduction = 0.0,
    required this.currentBalance,
    required this.currentRadar,
    required this.currentShadowNetwork,
    required this.currentInflation,
    required this.ownedPropertiesCount,
    required this.upgradedPropertiesCount,
    required this.activeCrisisSource,
    required this.activeCrisisTitle,
    required this.isAuditNextWeek,
    required this.auditRequiredNetwork,
    required this.topAssetName,
    required this.topAssetChangePercent,
    required this.bottomAssetName,
    required this.bottomAssetChangePercent,
    required this.totalPortfolioValue,
    required this.rivalMove,
    this.partyReportTitle,
    this.partyReportDetail,
  });

  double get netCashFlow =>
      expectedIncome +
      synergyBonusIncome -
      expectedUpkeep -
      expectedLoanInstallment -
      rivalMove.incomePenalty;
}

/// "HAFTA ATLA >>" tıklandığında o haftanın gelir, gider, kriz/denetim
/// ve piyasa durumunu özetleyen istihbarat raporu penceresi.
class WeeklyReportDialog extends StatelessWidget {
  final WeeklyReportSummary summary;

  const WeeklyReportDialog({
    super.key,
    required this.summary,
  });

  /// Rapor penceresini açar; kullanıcı haftayı ilerletmeyi onaylarsa true döner.
  static Future<bool> show(
    BuildContext context,
    WeeklyReportSummary summary,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => WeeklyReportDialog(summary: summary),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    final net = summary.netCashFlow;
    final isNetPositive = net >= 0;
    final willFailUpkeep = net < 0 && summary.currentBalance < (-net);
    final radarCooling = summary.currentRadar < 0.50;
    final auditSafe =
        summary.currentShadowNetwork >= summary.auditRequiredNetwork;

    return Dialog(
      backgroundColor: const Color(0xFF121620),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.65),
          width: 1.3,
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
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.assignment_outlined,
                      color: Color(0xFFD4AF37),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'HAFTALIK İSTİHBARAT RAPORU',
                          style: TextStyle(
                            fontSize: 12,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                        Text(
                          'Hafta ${summary.currentWeek} Sonu  →  Hafta ${summary.nextWeek}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: Color(0xFF262D3D), height: 1),
              const SizedBox(height: 14),

              // 1. Finansal Özet
              _buildSectionTitle('FİNANSAL ÖZET'),
              const SizedBox(height: 8),
              _buildInfoCard(
                children: [
                  _buildMetricRow(
                    label:
                        'Mülk Geliri (${summary.ownedPropertiesCount} mülk • ${summary.upgradedPropertiesCount} yükseltme)',
                    value: '+${MoneyFormatter.format(summary.expectedIncome)}',
                    valueColor: const Color(0xFF4ADE80),
                  ),
                  if (summary.activeSynergies.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _buildMetricRow(
                      label:
                          'Sinerji Bonusu (${summary.activeSynergies.map((s) => '${s.synergy.title} +%${s.synergy.bonusPercent}').join(', ')})',
                      value:
                          '+${MoneyFormatter.format(summary.synergyBonusIncome)}',
                      valueColor: const Color(0xFFD4AF37),
                    ),
                  ],
                  const SizedBox(height: 6),
                  _buildMetricRow(
                    label: 'Bakım & Sessizlik Payları',
                    value: '-${MoneyFormatter.format(summary.expectedUpkeep)}',
                    valueColor: const Color(0xFFE74C3C),
                  ),
                  if (summary.expectedLoanInstallment > 0) ...[
                    const SizedBox(height: 6),
                    _buildMetricRow(
                      label:
                          'Kredi Taksiti (${summary.activeLoanTitle ?? "Gölge Banka"})',
                      value:
                          '-${MoneyFormatter.formatTl(summary.expectedLoanInstallment)}',
                      valueColor: const Color(0xFFFF6B6B),
                    ),
                  ],
                  if (summary.rivalMove.incomePenalty > 0) ...[
                    const SizedBox(height: 6),
                    _buildMetricRow(
                      label: '${summary.rivalMove.familyName} Kesintisi',
                      value:
                          '-${MoneyFormatter.format(summary.rivalMove.incomePenalty)}',
                      valueColor: const Color(0xFFC084FC),
                    ),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 7),
                    child: Divider(color: Color(0xFF252C3A), height: 1),
                  ),
                  _buildMetricRow(
                    label: 'Beklenen Net Değişim',
                    value:
                        '${isNetPositive ? '+' : '-'}${MoneyFormatter.format(net.abs())}',
                    valueColor: isNetPositive
                        ? const Color(0xFF4ADE80)
                        : const Color(0xFFE74C3C),
                    isBold: true,
                  ),
                  if (willFailUpkeep) ...[
                    const SizedBox(height: 6),
                    Text(
                      summary.expectedLoanInstallment > 0
                          ? 'UYARI: Bakiye taksit/payları karşılamıyor! Radar +%8 ve Sadakat -%12 cezası uygulanacak.'
                          : 'UYARI: Bakiye payları karşılamıyor! Sadakat -%12 düşecek.',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFFFF4D4F),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),

              // 2. Kriz & Güvenlik Durumu
              _buildSectionTitle('KRİZ & RADAR ÖZETİ'),
              const SizedBox(height: 8),
              _buildInfoCard(
                children: [
                  _buildMetricRow(
                    label: 'Masadaki Kriz (${summary.activeCrisisSource})',
                    value: summary.activeCrisisTitle,
                    valueColor: const Color(0xFFF3E5AB),
                  ),
                  const SizedBox(height: 6),
                  _buildMetricRow(
                    label: 'Hafta Sonu Radar Etkisi',
                    value: radarCooling
                        ? '-%1 (Hafif Soğuma)'
                        : '+%3 (Yüksek Şüphe)',
                    valueColor: radarCooling
                        ? const Color(0xFF4ADE80)
                        : const Color(0xFFFF4D4F),
                  ),
                  if (summary.silentPropertiesCount > 0) ...[
                    const SizedBox(height: 6),
                    _buildMetricRow(
                      label:
                          'Paravan Modu (${summary.silentPropertiesCount} sessiz mülk)',
                      value:
                          '-%${(summary.silentRadarReduction * 100).round()} Radar',
                      valueColor: const Color(0xFF7DD3FC),
                    ),
                  ],
                  if (summary.isAuditNextWeek) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (auditSafe
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFFFF4D4F))
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: (auditSafe
                                  ? const Color(0xFF4ADE80)
                                  : const Color(0xFFFF4D4F))
                              .withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        auditSafe
                            ? 'DENETİM: Hafta ${summary.nextWeek} Merkez Bankası denetimi geliyor. Gölge Ağın (%${(summary.currentShadowNetwork * 100).round()}) yeterli, dosya sümen altı edilecek.'
                            : 'DENETİM UYARISI: Hafta ${summary.nextWeek} denetimi için en az %${(summary.auditRequiredNetwork * 100).round()} Ağ gerekiyor! Aksi halde Radar +%8 artacak.',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.35,
                          color: auditSafe
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFFF6B6B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),

              // 3. Rakip Faaliyeti (Kuzgun Ailesi)
              _buildSectionTitle(
                'RAKİP FAALİYETİ (${summary.rivalMove.familyName.toUpperCase()})',
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: summary.rivalMove.isHostileAction
                      ? const Color(0xFF23162B)
                      : const Color(0xFF171C27),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: summary.rivalMove.isHostileAction
                        ? const Color(0xFFC084FC).withValues(alpha: 0.65)
                        : const Color(0xFF252D3D),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      summary.rivalMove.isHostileAction
                          ? Icons.visibility_rounded
                          : Icons.shield_outlined,
                      size: 18,
                      color: summary.rivalMove.isHostileAction
                          ? const Color(0xFFC084FC)
                          : Colors.white54,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            summary.rivalMove.title,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: summary.rivalMove.isHostileAction
                                  ? const Color(0xFFE9D5FF)
                                  : Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            summary.rivalMove.description,
                            style: const TextStyle(
                              fontSize: 11,
                              height: 1.35,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 3.5 Cemiyet & Özel Davet Özeti (Bu hafta parti düzenlendiyse)
              if (summary.partyReportTitle != null &&
                  summary.partyReportDetail != null) ...[
                _buildSectionTitle('CEMİYET & DAVET ÖZETİ'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFF221526),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFF472B6).withValues(alpha: 0.65),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.celebration_rounded,
                        size: 18,
                        color: Color(0xFFF472B6),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              summary.partyReportTitle!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFBCFE8),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              summary.partyReportDetail!,
                              style: const TextStyle(
                                fontSize: 11,
                                height: 1.35,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // 4. Piyasa Durumu
              _buildSectionTitle('PİYASA DURUMU'),
              const SizedBox(height: 8),
              _buildInfoCard(
                children: [
                  _buildMetricRow(
                    label: 'En Çok Yükselen',
                    value:
                        '${summary.topAssetName} (${summary.topAssetChangePercent >= 0 ? '+' : ''}%${summary.topAssetChangePercent.toStringAsFixed(1)})',
                    valueColor: const Color(0xFF4ADE80),
                  ),
                  const SizedBox(height: 6),
                  _buildMetricRow(
                    label: 'En Zayıf Performans',
                    value:
                        '${summary.bottomAssetName} (${summary.bottomAssetChangePercent >= 0 ? '+' : ''}%${summary.bottomAssetChangePercent.toStringAsFixed(1)})',
                    valueColor: const Color(0xFFE74C3C),
                  ),
                  const SizedBox(height: 6),
                  _buildMetricRow(
                    label: 'Emtia Portföy Değeri',
                    value: MoneyFormatter.format(summary.totalPortfolioValue),
                    valueColor: const Color(0xFFD4AF37),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Aksiyon Butonları
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Color(0xFF333C4F)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text(
                        'Vazgeç',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(
                        'HAFTA ${summary.nextWeek}\'E GEÇ >>',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          letterSpacing: 0.6,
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
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 10,
        letterSpacing: 1.2,
        fontWeight: FontWeight.bold,
        color: Colors.white54,
      ),
    );
  }

  Widget _buildInfoCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF171C27),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF252D3D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _buildMetricRow({
    required String label,
    required String value,
    required Color valueColor,
    bool isBold = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: isBold ? Colors.white : Colors.white70,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 4,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 11.5,
              color: valueColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
