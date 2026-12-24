import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../data/models/region_model.dart';
import '../services/synergy_service.dart';

/// Geniş ekranlarda (web/masaüstü) Harita ekranındaki mülk alanının yanında
/// gösterilen "Bölge & Ekonomi Özeti" yan paneli.
/// - Bölge kontrol % ilerlemesi
/// - Haftalık Gelir / Gider / Net mini çubuk grafiği
/// - Hızlı Erişim: Müzayede, Siyaset, Kamu İhaleleri, Sabotaj, Kurmaylar, Analiz
class MapEconomySidebar extends StatelessWidget {
  final RegionModel selectedRegion;
  final bool isRegionLocked;
  final ActiveSynergyResult? activeSynergy;
  final double weeklyGrossIncome;
  final double weeklyExpense;
  final bool isAuctionOpen;
  final VoidCallback? onOpenAuction;
  final VoidCallback? onOpenPolitics;
  final VoidCallback? onOpenTenders;
  final VoidCallback? onOpenSabotage;
  final VoidCallback? onOpenAdvisors;
  final VoidCallback? onOpenEconomyCharts;

  const MapEconomySidebar({
    super.key,
    required this.selectedRegion,
    required this.isRegionLocked,
    this.activeSynergy,
    required this.weeklyGrossIncome,
    required this.weeklyExpense,
    this.isAuctionOpen = false,
    this.onOpenAuction,
    this.onOpenPolitics,
    this.onOpenTenders,
    this.onOpenSabotage,
    this.onOpenAdvisors,
    this.onOpenEconomyCharts,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (selectedRegion.controlProgress * 100).round();
    final ownedInRegion =
        selectedRegion.properties.where((p) => p.isOwned).length;
    final totalInRegion = selectedRegion.properties.length;
    final weeklyNet = weeklyGrossIncome - weeklyExpense;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF131823),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF283144)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Başlık
            Row(
              children: [
                const Icon(
                  Icons.dashboard_customize_rounded,
                  size: 14,
                  color: Color(0xFFD4AF37),
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'BÖLGE & EKONOMİ ÖZETİ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.9,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                ),
                if (onOpenEconomyCharts != null)
                  InkWell(
                    onTap: onOpenEconomyCharts,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFF38BDF8).withValues(alpha: 0.6),
                        ),
                      ),
                      child: const Text(
                        'Grafik',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF7DD3FC),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 9),

            // Bölge Kontrol % Kartı
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFF0E131C),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF222A3A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          selectedRegion.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Text(
                        isRegionLocked ? 'KİLİTLİ' : '%$pct',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: isRegionLocked
                              ? const Color(0xFFFF6B6B)
                              : (selectedRegion.isConquered
                                  ? const Color(0xFF4ADE80)
                                  : const Color(0xFFD4AF37)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: selectedRegion.controlProgress.clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: const Color(0xFF1E2534),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        selectedRegion.isConquered
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFFD4AF37),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Mülk: $ownedInRegion / $totalInRegion',
                        style: const TextStyle(
                          fontSize: 9.8,
                          color: Colors.white60,
                        ),
                      ),
                      if (activeSynergy != null)
                        Text(
                          '+%${activeSynergy!.synergy.bonusPercent} Sinerji',
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),

            // Haftalık Gelir / Gider Mini Grafiği
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFF0E131C),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF222A3A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HAFTALIK NAKİT AKIŞI',
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w900,
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 54,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _IncomeExpenseMiniBarPainter(
                        income: weeklyGrossIncome,
                        expense: weeklyExpense,
                        net: weeklyNet,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildCashRow(
                    'Gelir',
                    '+${MoneyFormatter.formatTl(weeklyGrossIncome)}',
                    const Color(0xFF4ADE80),
                  ),
                  const SizedBox(height: 2),
                  _buildCashRow(
                    'Gider',
                    '-${MoneyFormatter.formatTl(weeklyExpense)}',
                    const Color(0xFFFF6B6B),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Divider(color: Color(0xFF232B3A), height: 1),
                  ),
                  _buildCashRow(
                    'Net',
                    '${weeklyNet >= 0 ? '+' : ''}${MoneyFormatter.formatTl(weeklyNet)}',
                    weeklyNet >= 0
                        ? const Color(0xFFD4AF37)
                        : const Color(0xFFFF4D4F),
                    isBold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),

            // Hızlı Erişim Komuta Butonları
            const Text(
              'HIZLI ERİŞİM',
              style: TextStyle(
                fontSize: 9,
                letterSpacing: 0.9,
                fontWeight: FontWeight.w900,
                color: Colors.white54,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (onOpenAuction != null)
                  _buildQuickButton(
                    icon: Icons.gavel_rounded,
                    label: isAuctionOpen ? 'Müzayede!' : 'Müzayede',
                    color: const Color(0xFFD4AF37),
                    highlight: isAuctionOpen,
                    onTap: onOpenAuction!,
                  ),
                if (onOpenPolitics != null)
                  _buildQuickButton(
                    icon: Icons.account_balance_rounded,
                    label: 'Siyaset',
                    color: const Color(0xFF38BDF8),
                    onTap: onOpenPolitics!,
                  ),
                if (onOpenTenders != null)
                  _buildQuickButton(
                    icon: Icons.domain_verification_rounded,
                    label: 'İhaleler',
                    color: const Color(0xFF4ADE80),
                    onTap: onOpenTenders!,
                  ),
                if (onOpenSabotage != null)
                  _buildQuickButton(
                    icon: Icons.bolt_rounded,
                    label: 'Sabotaj',
                    color: const Color(0xFFFF6B6B),
                    onTap: onOpenSabotage!,
                  ),
                if (onOpenAdvisors != null)
                  _buildQuickButton(
                    icon: Icons.military_tech_rounded,
                    label: 'Kurmaylar',
                    color: const Color(0xFFC084FC),
                    onTap: onOpenAdvisors!,
                  ),
                if (onOpenEconomyCharts != null)
                  _buildQuickButton(
                    icon: Icons.pie_chart_rounded,
                    label: 'Analiz',
                    color: const Color(0xFF2DD4BF),
                    onTap: onOpenEconomyCharts!,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashRow(
    String label,
    String value,
    Color color, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9.8,
            color: isBold ? Colors.white : Colors.white60,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickButton({
    required IconData icon,
    required String label,
    required Color color,
    bool highlight = false,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 112,
      height: 30,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: highlight ? Colors.black : color,
          backgroundColor: highlight
              ? color
              : color.withValues(alpha: 0.12),
          side: BorderSide(
            color: color.withValues(alpha: highlight ? 1.0 : 0.55),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 12.5),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 9.8,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _IncomeExpenseMiniBarPainter extends CustomPainter {
  final double income;
  final double expense;
  final double net;

  const _IncomeExpenseMiniBarPainter({
    required this.income,
    required this.expense,
    required this.net,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = [income.abs(), expense.abs(), net.abs(), 1.0]
        .reduce((a, b) => a > b ? a : b);

    final baseLineY = size.height - 4;
    canvas.drawLine(
      Offset(0, baseLineY),
      Offset(size.width, baseLineY),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..strokeWidth = 1,
    );

    final items = [
      (income.abs(), const Color(0xFF4ADE80)),
      (expense.abs(), const Color(0xFFFF6B6B)),
      (net.abs(), net >= 0 ? const Color(0xFFD4AF37) : const Color(0xFFFF4D4F)),
    ];

    final slotWidth = size.width / items.length;
    final barWidth = (slotWidth * 0.52).clamp(16.0, 42.0);
    final usableHeight = (size.height - 10).clamp(6.0, size.height);

    for (int i = 0; i < items.length; i++) {
      final value = items[i].$1;
      final color = items[i].$2;
      final h = ((value / maxVal) * usableHeight).clamp(4.0, usableHeight);
      final left = (i * slotWidth) + (slotWidth - barWidth) / 2;
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, baseLineY - h, barWidth, h),
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
      );

      canvas.drawRRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color,
              color.withValues(alpha: 0.35),
            ],
          ).createShader(rect.outerRect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _IncomeExpenseMiniBarPainter oldDelegate) {
    return oldDelegate.income != income ||
        oldDelegate.expense != expense ||
        oldDelegate.net != net;
  }
}
