import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/market_asset_model.dart';
import 'dialog_cover_banner.dart';

/// Varlık dağılımı kalemi (pasta/halka grafiği ve yatay çubuklar için).
class AssetAllocationSlice {
  final String label;
  final double value;
  final Color color;
  final IconData icon;

  const AssetAllocationSlice({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });
}

/// Üst bardaki Bakiye / Analiz veya Profil ekranından açılan
/// CustomPainter tabanlı "Ekonomi & Varlık Analizi" penceresi.
class EconomyChartsDialog extends StatelessWidget {
  final int currentWeek;
  final List<EconomySnapshot> history;
  final double cashValue;
  final double propertiesValue;
  final double marketPortfolioValue;
  final double tendersAndLuxuryValue;
  final double weeklyGrossIncome;
  final double weeklyExpense;

  const EconomyChartsDialog({
    super.key,
    required this.currentWeek,
    required this.history,
    required this.cashValue,
    required this.propertiesValue,
    required this.marketPortfolioValue,
    required this.tendersAndLuxuryValue,
    required this.weeklyGrossIncome,
    required this.weeklyExpense,
  });

  static Future<void> show(
    BuildContext context, {
    required int currentWeek,
    required List<EconomySnapshot> history,
    required double cashValue,
    required double propertiesValue,
    required double marketPortfolioValue,
    required double tendersAndLuxuryValue,
    required double weeklyGrossIncome,
    required double weeklyExpense,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => EconomyChartsDialog(
        currentWeek: currentWeek,
        history: history,
        cashValue: cashValue,
        propertiesValue: propertiesValue,
        marketPortfolioValue: marketPortfolioValue,
        tendersAndLuxuryValue: tendersAndLuxuryValue,
        weeklyGrossIncome: weeklyGrossIncome,
        weeklyExpense: weeklyExpense,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalWealth = cashValue +
        propertiesValue +
        marketPortfolioValue +
        tendersAndLuxuryValue;
    final weeklyNet = weeklyGrossIncome - weeklyExpense;

    final effectiveHistory = history.isNotEmpty
        ? history
        : [
            EconomySnapshot(
              week: currentWeek,
              totalWealth: totalWealth,
              weeklyNetIncome: weeklyNet,
              weeklyGrossIncome: weeklyGrossIncome,
              weeklyExpense: weeklyExpense,
            ),
          ];

    final slices = [
      AssetAllocationSlice(
        label: 'Nakit & İzli Para',
        value: cashValue.clamp(0.0, double.infinity),
        color: const Color(0xFF4ADE80),
        icon: Icons.payments_rounded,
      ),
      AssetAllocationSlice(
        label: 'Mülk Portföyü',
        value: propertiesValue.clamp(0.0, double.infinity),
        color: const Color(0xFFD4AF37),
        icon: Icons.business_rounded,
      ),
      AssetAllocationSlice(
        label: 'Borsa & Emtia',
        value: marketPortfolioValue.clamp(0.0, double.infinity),
        color: const Color(0xFF38BDF8),
        icon: Icons.candlestick_chart_rounded,
      ),
      AssetAllocationSlice(
        label: 'İhaleler & Lüks',
        value: tendersAndLuxuryValue.clamp(0.0, double.infinity),
        color: const Color(0xFFC084FC),
        icon: Icons.diamond_rounded,
      ),
    ];

    return Dialog(
      backgroundColor: const Color(0xFF10141D),
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFD4AF37), width: 1.2),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 700),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Üst Sinematik Banner (assets/images/economy_hub.jpg + karanlık gradient overlay)
              Stack(
                children: [
                  DialogCoverBanner(
                    imagePath: FeatureCoverAssets.analysis,
                    badgeText: 'EKONOMİ ANALİZİ',
                    rightBadgeText: 'HAFTA $currentWeek',
                    title: 'Ekonomi & Varlık Analizi',
                    subtitle:
                        'Son ${effectiveHistory.length} haftalık servet eğrisi ve portföy dağılımı',
                    accentColor: const Color(0xFFD4AF37),
                    fallbackIcon: Icons.analytics_rounded,
                    height: 136,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(17),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: const CircleBorder(),
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
              // 3'lü KPI Özeti
              Row(
                children: [
                  Expanded(
                    child: _buildKpiBox(
                      label: 'TOPLAM SERVET',
                      value: MoneyFormatter.formatTl(totalWealth),
                      color: const Color(0xFFD4AF37),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiBox(
                      label: 'HAFTALIK GELİR',
                      value: '+${MoneyFormatter.formatTl(weeklyGrossIncome)}',
                      color: const Color(0xFF4ADE80),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiBox(
                      label: 'HAFTALIK NET',
                      value:
                          '${weeklyNet >= 0 ? '+' : ''}${MoneyFormatter.formatTl(weeklyNet)}',
                      color: weeklyNet >= 0
                          ? const Color(0xFF38BDF8)
                          : const Color(0xFFFF4D4F),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Grafik 1: Son 10 Hafta Toplam Servet & Haftalık Net Gelir Çizgi/Alan Grafiği
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF151A26),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF263044)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'SON 10 HAFTA SERVET & NET AKIŞ',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 0.9,
                            fontWeight: FontWeight.w900,
                            color: Colors.white70,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildLegendDot('Servet', const Color(0xFFD4AF37)),
                            const SizedBox(width: 10),
                            _buildLegendDot(
                              'Net Gelir',
                              const Color(0xFF4ADE80),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 158,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _WealthHistoryChartPainter(
                          snapshots: effectiveHistory,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: effectiveHistory.map((s) {
                        return Text(
                          'H${s.week}',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 9,
                            color: Colors.white54,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Grafik 2: Varlık Dağılımı (Pasta/Halka + Yatay Çubuklar)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF151A26),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF263044)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'VARLIK DAĞILIMI (MÜLK, NAKİT, BORSA, İHALELER)',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 0.85,
                        fontWeight: FontWeight.w900,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 108,
                          height: 108,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(108, 108),
                                painter: _AllocationDonutPainter(
                                  slices: slices,
                                  total: totalWealth,
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'TOPLAM',
                                    style: TextStyle(
                                      fontSize: 8,
                                      color: Colors.white54,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    _compactTl(totalWealth),
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFFD4AF37),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            children: slices.map((slice) {
                              final share = totalWealth > 0
                                  ? (slice.value / totalWealth).clamp(0.0, 1.0)
                                  : 0.0;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          slice.icon,
                                          size: 12,
                                          color: slice.color,
                                        ),
                                        const SizedBox(width: 5),
                                        Expanded(
                                          child: Text(
                                            slice.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '%${(share * 100).toStringAsFixed(0)}',
                                          style: TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 10,
                                            fontWeight: FontWeight.w900,
                                            color: slice.color,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: share,
                                        minHeight: 5,
                                        backgroundColor:
                                            const Color(0xFF0C1018),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          slice.color,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      MoneyFormatter.formatTl(slice.value),
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 9.5,
                                        color: Colors.white54,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Kapat',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiBox({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF151A26),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8.2,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
              color: Colors.white54,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 9.5, color: Colors.white70),
        ),
      ],
    );
  }

  String _compactTl(double value) {
    if (value.abs() >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M ₺';
    }
    if (value.abs() >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K ₺';
    }
    return '${value.toStringAsFixed(0)} ₺';
  }
}

class _WealthHistoryChartPainter extends CustomPainter {
  final List<EconomySnapshot> snapshots;

  const _WealthHistoryChartPainter({required this.snapshots});

  @override
  void paint(Canvas canvas, Size size) {
    if (snapshots.isEmpty || size.width <= 0 || size.height <= 0) return;

    final data = snapshots.length == 1
        ? [snapshots.first, snapshots.first]
        : snapshots;

    // Yatay ızgara çizgileri
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1.0;
    for (int i = 0; i <= 3; i++) {
      final y = (size.height - 16) * (i / 3) + 8;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 1. Toplam Servet (Altın alan + çizgi)
    _drawSeries(
      canvas: canvas,
      size: size,
      values: data.map((s) => s.totalWealth).toList(),
      color: const Color(0xFFD4AF37),
      fillArea: true,
      strokeWidth: 2.3,
    );

    // 2. Haftalık Net Gelir (Zümrüt çizgi — kendi ölçeğinde normalize edilir)
    _drawSeries(
      canvas: canvas,
      size: size,
      values: data.map((s) => s.weeklyNetIncome).toList(),
      color: const Color(0xFF4ADE80),
      fillArea: false,
      strokeWidth: 1.9,
    );
  }

  void _drawSeries({
    required Canvas canvas,
    required Size size,
    required List<double> values,
    required Color color,
    required bool fillArea,
    required double strokeWidth,
  }) {
    double minVal = values.first;
    double maxVal = values.first;
    for (final v in values) {
      if (v < minVal) minVal = v;
      if (v > maxVal) maxVal = v;
    }
    final range = maxVal - minVal;
    const padY = 12.0;
    final usableH = (size.height - padY * 2).clamp(1.0, size.height);
    final stepX = size.width / (values.length - 1);

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = i * stepX;
      final norm = range <= 0.01 ? 0.55 : (values[i] - minVal) / range;
      final y = size.height - padY - (norm * usableH);
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    if (fillArea) {
      final areaPath = Path.from(path)
        ..lineTo(points.last.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close();
      final areaPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.28),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill;
      canvas.drawPath(areaPath, areaPaint);
    }

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    // Veri noktaları
    final dotPaint = Paint()..color = color;
    for (final pt in points) {
      canvas.drawCircle(pt, 2.7, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WealthHistoryChartPainter oldDelegate) {
    return oldDelegate.snapshots != snapshots;
  }
}

class _AllocationDonutPainter extends CustomPainter {
  final List<AssetAllocationSlice> slices;
  final double total;

  const _AllocationDonutPainter({
    required this.slices,
    required this.total,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) / 2) - 8;
    const strokeWidth = 13.0;

    final trackPaint = Paint()
      ..color = const Color(0xFF0C1018)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (total <= 0.01) return;

    double startAngle = -pi / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    for (final slice in slices) {
      if (slice.value <= 0.01) continue;
      final sweep = (slice.value / total) * 2 * pi;
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        rect,
        startAngle,
        (sweep - 0.03).clamp(0.02, 2 * pi),
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _AllocationDonutPainter oldDelegate) {
    return oldDelegate.total != total || oldDelegate.slices != slices;
  }
}
