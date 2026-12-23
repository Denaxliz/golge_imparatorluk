import 'package:material_ui/material_ui.dart';

/// Her emtia kartı içinde son 6 haftanın fiyat eğilimini gösteren
/// CustomPaint tabanlı mini çizgi grafik (sparkline) bileşeni.
class PriceSparkline extends StatelessWidget {
  final List<double> prices;
  final bool isPositive;
  final double width;
  final double height;

  const PriceSparkline({
    super.key,
    required this.prices,
    required this.isPositive,
    this.width = 76,
    this.height = 28,
  });

  @override
  Widget build(BuildContext context) {
    final lineColor =
        isPositive ? const Color(0xFF4ADE80) : const Color(0xFFFF4D4F);

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SparklinePainter(
          prices: prices,
          lineColor: lineColor,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> prices;
  final Color lineColor;

  const _SparklinePainter({
    required this.prices,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (prices.isEmpty || size.width <= 0 || size.height <= 0) return;

    // Tek veri noktası varsa yatay bir başlangıç çizgisi çiz
    final pointsData = prices.length == 1 ? [prices.first, prices.first] : prices;

    double minVal = pointsData.first;
    double maxVal = pointsData.first;
    for (final p in pointsData) {
      if (p < minVal) minVal = p;
      if (p > maxVal) maxVal = p;
    }

    final range = maxVal - minVal;
    const verticalPad = 4.0;
    final usableHeight = (size.height - (verticalPad * 2)).clamp(1.0, size.height);
    final stepX = size.width / (pointsData.length - 1);

    final offsets = <Offset>[];
    for (int i = 0; i < pointsData.length; i++) {
      final x = i * stepX;
      final normalized =
          range <= 0.0000001 ? 0.5 : (pointsData[i] - minVal) / range;
      final y = size.height - verticalPad - (normalized * usableHeight);
      offsets.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (int i = 1; i < offsets.length; i++) {
      linePath.lineTo(offsets[i].dx, offsets[i].dy);
    }

    // Çizgi altı hafif gradyan dolgu
    final fillPath = Path.from(linePath)
      ..lineTo(offsets.last.dx, size.height)
      ..lineTo(offsets.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.24),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // Ana fiyat çizgisi
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // Son noktada küçük vurgu noktası
    final lastPoint = offsets.last;
    canvas.drawCircle(
      lastPoint,
      3.5,
      Paint()..color = lineColor.withValues(alpha: 0.30),
    );
    canvas.drawCircle(
      lastPoint,
      2.1,
      Paint()..color = lineColor,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    if (oldDelegate.lineColor != lineColor) return true;
    if (oldDelegate.prices.length != prices.length) return true;
    for (int i = 0; i < prices.length; i++) {
      if (oldDelegate.prices[i] != prices[i]) return true;
    }
    return false;
  }
}
