import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/rival_move_model.dart';
import '../services/economy_cycle_service.dart';
import '../services/synergy_service.dart';
import '../services/weekly_simulation_service.dart';
import 'weekly_summary_card.dart';

/// Haftalık "GÖLGE POSTASI" gazete kupürüne aktarılan tüm mali ve şehir özeti verileri.
class NewspaperReportData {
  final int currentWeek;
  final int nextWeek;
  final double expectedIncome;
  final double synergyBonusIncome;
  final List<ActiveSynergyResult> activeSynergies;
  final double expectedUpkeepExcludingSecurity;
  final double securitySalaries;
  final int hiredSecurityCount;
  final bool hasBodyguardProtection;
  final double expectedLoanInstallment;
  final String? activeLoanTitle;
  final double dirtyCashBeforeLaunder;
  final double launderedGross;
  final double launderedNet;
  final double launderingCommission;
  final EconomicCycleInfo? economicCycle;
  final int silentPropertiesCount;
  final double silentRadarReduction;
  final double currentBalance;
  final double currentRadar;
  final double currentShadowNetwork;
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
  final String? latestTabloidHeadline;
  final String? partyReportTitle;
  final String? partyReportDetail;
  final String? latestStoryOrEventHeadline;
  final WeeklySimulationReport? simulationSummary;

  const NewspaperReportData({
    required this.currentWeek,
    required this.nextWeek,
    required this.expectedIncome,
    this.synergyBonusIncome = 0.0,
    this.activeSynergies = const [],
    required this.expectedUpkeepExcludingSecurity,
    this.securitySalaries = 0.0,
    this.hiredSecurityCount = 0,
    this.hasBodyguardProtection = false,
    this.expectedLoanInstallment = 0.0,
    this.activeLoanTitle,
    this.dirtyCashBeforeLaunder = 0.0,
    this.launderedGross = 0.0,
    this.launderedNet = 0.0,
    this.launderingCommission = 0.0,
    this.economicCycle,
    this.silentPropertiesCount = 0,
    this.silentRadarReduction = 0.0,
    required this.currentBalance,
    required this.currentRadar,
    required this.currentShadowNetwork,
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
    this.latestTabloidHeadline,
    this.partyReportTitle,
    this.partyReportDetail,
    this.latestStoryOrEventHeadline,
    this.simulationSummary,
  });

  double get totalUpkeep => expectedUpkeepExcludingSecurity + securitySalaries;

  double get effectiveRivalPenalty => hasBodyguardProtection
      ? rivalMove.incomePenalty * 0.5
      : rivalMove.incomePenalty;

  double get netCleanCashFlow =>
      expectedIncome +
      synergyBonusIncome +
      launderedNet -
      totalUpkeep -
      expectedLoanInstallment -
      effectiveRivalPenalty;

  /// Haftanın öne çıkan olayına göre büyük gazete manşetini belirler.
  String get leadHeadline {
    if (rivalMove.isHostileAction) {
      return '${rivalMove.familyName.toUpperCase()} HAREKETE GEÇTİ: ${rivalMove.title.toUpperCase()}!';
    }
    if (partyReportTitle != null) {
      return 'CEMİYET GECEYE KİLİTLENDİ: ${partyReportTitle!.toUpperCase()}!';
    }
    if (isAuditNextWeek) {
      return 'ANKARA\'DAN DENETİM EMRİ: HESAPLAR MERCEK ALTINDA!';
    }
    if (latestStoryOrEventHeadline != null &&
        latestStoryOrEventHeadline!.isNotEmpty) {
      return latestStoryOrEventHeadline!.toUpperCase();
    }
    if (launderedNet > 0) {
      return 'PİYASADA SESSİZ NAKİT AKIŞI: ${MoneyFormatter.formatTl(launderedNet)} TEMİZLENDİ';
    }
    if (currentRadar >= 0.65) {
      return 'MALİ SUÇLAR ALARMI: GÖLGE AĞDA SICAKLIK ARTIYOR!';
    }
    return 'ŞEHİRDE DENGELER DEĞİŞİYOR: ${topAssetName.toUpperCase()} ZİRVEDE!';
  }

  String get leadSubheadline {
    if (rivalMove.isHostileAction) {
      return hasBodyguardProtection
          ? '${rivalMove.description} (Yakın Koruma Ekibi hasarı %50 azalttı.)'
          : rivalMove.description;
    }
    if (partyReportDetail != null) {
      return partyReportDetail!;
    }
    if (latestTabloidHeadline != null && latestTabloidHeadline!.isNotEmpty) {
      return latestTabloidHeadline!;
    }
    return 'Hafta $currentWeek kapanırken kulislerde yeni mülk devirleri ve borsa hareketleri konuşuluyor.';
  }
}

/// "HAFTA ATLA >>" tıklandığında çıkan koyu temalı haftalık "GÖLGE POSTASI" gazete kupürü.
class NewspaperDialog extends StatelessWidget {
  final NewspaperReportData data;

  const NewspaperDialog({
    super.key,
    required this.data,
  });

  static Future<bool> show(
    BuildContext context,
    NewspaperReportData data,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => NewspaperDialog(data: data),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    final net = data.netCleanCashFlow;
    final isNetPositive = net >= 0;
    final willFailUpkeep = net < 0 && data.currentBalance < (-net);
    final remainingDirty =
        (data.dirtyCashBeforeLaunder - data.launderedGross).clamp(0.0, double.infinity);

    return Dialog(
      backgroundColor: const Color(0xFF111319),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.72),
          width: 1.4,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // GAZETE ÜST ŞERİDİ (Tarih / Sayı / Dönem)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SAYI #${data.currentWeek}  •  HF ${data.currentWeek} → ${data.nextWeek}',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9.5,
                      color: Colors.white60,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (data.economicCycle != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color:
                            data.economicCycle!.color.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color:
                              data.economicCycle!.color.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Text(
                        data.economicCycle!.shortTag,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                          color: data.economicCycle!.color,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Container(height: 2, color: const Color(0xFFD4AF37)),
              const SizedBox(height: 5),

              // GÖLGE POSTASI MASTHEAD
              const Text(
                'GÖLGE POSTASI',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3.2,
                  color: Color(0xFFF3E5AB),
                ),
              ),
              const Text(
                'HAFTALIK İSTİHBARAT • EKONOMİ • CEMİYET GAZETESİ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 8.5,
                  letterSpacing: 1.4,
                  color: Colors.white54,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                height: 1,
                color: const Color(0xFFD4AF37).withValues(alpha: 0.55),
              ),
              const SizedBox(height: 11),

              // BÜYÜK MANŞET KUPÜRÜ
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFF171A23),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: data.rivalMove.isHostileAction
                        ? const Color(0xFFC084FC).withValues(alpha: 0.65)
                        : const Color(0xFF2D3342),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFC0392B),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'MANŞET',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.9,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            'Masadaki Dosya: ${data.activeCrisisSource}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 9.5,
                              color: Colors.white54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      data.leadHeadline,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        height: 1.25,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      data.leadSubheadline,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.38,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // HAFTALIK SİMÜLASYON DÖNGÜSÜ ÖZETİ (4 KOMPAKT BLOK)
              if (data.simulationSummary != null) ...[
                WeeklySummaryCard(report: data.simulationSummary!),
                const SizedBox(height: 10),
              ],

              // 2 KOMPAKT BÖLÜM: MALİ ÖZET & ŞEHİR / CEMİYET
              _buildFinancialColumn(
                net: net,
                isNetPositive: isNetPositive,
                willFailUpkeep: willFailUpkeep,
                remainingDirty: remainingDirty,
              ),
              const SizedBox(height: 10),
              _buildCityAndSocietyColumn(),
              const SizedBox(height: 16),

              // AKSİYON BUTONLARI
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Color(0xFF333C4F)),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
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
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(
                        'HAFTA ${data.nextWeek}\'E GEÇ >>',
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

  Widget _buildFinancialColumn({
    required double net,
    required bool isNetPositive,
    required bool willFailUpkeep,
    required double remainingDirty,
  }) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF151923),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF252D3D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 13,
                color: Color(0xFFD4AF37),
              ),
              SizedBox(width: 5),
              Text(
                'MALİ ÖZET',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFD4AF37),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _metricRow(
            'Mülk Geliri (${data.ownedPropertiesCount} mülk)',
            '+${MoneyFormatter.formatTl(data.expectedIncome)}',
            const Color(0xFF4ADE80),
          ),
          if (data.synergyBonusIncome > 0) ...[
            const SizedBox(height: 5),
            _metricRow(
              'Sinerji Bonusu',
              '+${MoneyFormatter.formatTl(data.synergyBonusIncome)}',
              const Color(0xFFD4AF37),
            ),
          ],
          if (data.dirtyCashBeforeLaunder > 0) ...[
            const SizedBox(height: 5),
            _metricRow(
              data.launderedNet > 0
                  ? 'Aklanan Para (-%10 fire • Kalan İzli: ${MoneyFormatter.formatTl(remainingDirty)})'
                  : 'Aklanan Para (Aktif mülk gerekli)',
              data.launderedNet > 0
                  ? '+${MoneyFormatter.formatTl(data.launderedNet)}'
                  : '0,00 TL',
              const Color(0xFFFB923C),
            ),
          ],
          const SizedBox(height: 5),
          _metricRow(
            'Bakım, Lüks & Sus Payları',
            '-${MoneyFormatter.formatTl(data.expectedUpkeepExcludingSecurity)}',
            const Color(0xFFE74C3C),
          ),
          if (data.securitySalaries > 0) ...[
            const SizedBox(height: 5),
            _metricRow(
              'Güvenlik Maaşı (${data.hiredSecurityCount} birim)',
              '-${MoneyFormatter.formatTl(data.securitySalaries)}',
              const Color(0xFF2DD4BF),
            ),
          ],
          if (data.expectedLoanInstallment > 0) ...[
            const SizedBox(height: 5),
            _metricRow(
              'Kredi Taksiti (${data.activeLoanTitle ?? "Banka"})',
              '-${MoneyFormatter.formatTl(data.expectedLoanInstallment)}',
              const Color(0xFFFF6B6B),
            ),
          ],
          if (data.effectiveRivalPenalty > 0) ...[
            const SizedBox(height: 5),
            _metricRow(
              data.hasBodyguardProtection
                  ? '${data.rivalMove.familyName} Kesintisi (%50 Korundu)'
                  : '${data.rivalMove.familyName} Kesintisi',
              '-${MoneyFormatter.formatTl(data.effectiveRivalPenalty)}',
              const Color(0xFFC084FC),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Divider(color: Color(0xFF262E3F), height: 1),
          ),
          _metricRow(
            'Beklenen Net Temiz Değişim',
            '${isNetPositive ? '+' : '-'}${MoneyFormatter.formatTl(net.abs())}',
            isNetPositive ? const Color(0xFF4ADE80) : const Color(0xFFFF4D4F),
            isBold: true,
          ),
          if (willFailUpkeep) ...[
            const SizedBox(height: 6),
            Text(
              data.expectedLoanInstallment > 0
                  ? 'UYARI: Bakiye taksit/giderleri karşılamıyor! Radar +%8 ve Sadakat -%12 cezası uygulanacak.'
                  : 'UYARI: Bakiye giderleri karşılamıyor! Sadakat -%12 düşecek.',
              style: const TextStyle(
                fontSize: 10.5,
                color: Color(0xFFFF4D4F),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCityAndSocietyColumn() {
    final auditSafe = data.currentShadowNetwork >= data.auditRequiredNetwork;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF151923),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF252D3D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(
                Icons.newspaper_rounded,
                size: 13,
                color: Color(0xFFF472B6),
              ),
              SizedBox(width: 5),
              Text(
                'ŞEHİR & CEMİYET',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFF472B6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _metricRow(
            'Piyasa Lideri',
            '${data.topAssetName} (${data.topAssetChangePercent >= 0 ? '+' : ''}%${data.topAssetChangePercent.toStringAsFixed(1)})',
            const Color(0xFF4ADE80),
          ),
          const SizedBox(height: 5),
          _metricRow(
            'Piyasa Zayıfı / Portföy',
            '${data.bottomAssetName} • ${MoneyFormatter.formatTl(data.totalPortfolioValue)}',
            const Color(0xFFD4AF37),
          ),
          const SizedBox(height: 5),
          _metricRow(
            'Masadaki Kriz',
            data.activeCrisisTitle,
            const Color(0xFFF3E5AB),
          ),
          if (data.silentPropertiesCount > 0) ...[
            const SizedBox(height: 5),
            _metricRow(
              'Paravan Modu (${data.silentPropertiesCount} mülk)',
              '-%${(data.silentRadarReduction * 100).round()} Radar',
              const Color(0xFF7DD3FC),
            ),
          ],
          if (data.latestTabloidHeadline != null &&
              data.latestTabloidHeadline!.isNotEmpty) ...[
            const SizedBox(height: 7),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1522),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: const Color(0xFFF472B6).withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                data.latestTabloidHeadline!,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFFFBCFE8),
                  height: 1.32,
                ),
              ),
            ),
          ],
          if (data.isAuditNextWeek) ...[
            const SizedBox(height: 7),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (auditSafe
                        ? const Color(0xFF4ADE80)
                        : const Color(0xFFFF4D4F))
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: (auditSafe
                          ? const Color(0xFF4ADE80)
                          : const Color(0xFFFF4D4F))
                      .withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                auditSafe
                    ? 'DENETİM: Hafta ${data.nextWeek} Merkez Bankası denetimi geliyor; Gölge Ağın yeterli.'
                    : 'DENETİM UYARISI: Hafta ${data.nextWeek} denetimi için en az %${(data.auditRequiredNetwork * 100).round()} Ağ gerekiyor!',
                style: TextStyle(
                  fontSize: 10.5,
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
    );
  }

  Widget _metricRow(
    String label,
    String value,
    Color valueColor, {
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
              fontSize: 11,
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
              fontSize: 11,
              color: valueColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
