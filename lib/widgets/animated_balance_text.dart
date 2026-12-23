import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';

/// Bakiye değiştiğinde rakamları akıcı şekilde yeni değere kaydıran ve
/// artışta yeşil, azalışta kırmızı kısa süreli parlama efekti veren sayaç widget'ı.
class AnimatedBalanceText extends StatefulWidget {
  final double balance;
  final TextStyle? style;
  final Duration countDuration;
  final Duration flashDuration;

  const AnimatedBalanceText({
    super.key,
    required this.balance,
    this.style,
    this.countDuration = const Duration(milliseconds: 650),
    this.flashDuration = const Duration(milliseconds: 800),
  });

  @override
  State<AnimatedBalanceText> createState() => _AnimatedBalanceTextState();
}

class _AnimatedBalanceTextState extends State<AnimatedBalanceText>
    with SingleTickerProviderStateMixin {
  static const Color _defaultColor = Color(0xFF4ADE80);
  static const Color _increaseGlowColor = Color(0xFF86EFAC);
  static const Color _decreaseGlowColor = Color(0xFFFF4D4F);

  late double _fromBalance;
  late double _toBalance;
  late final AnimationController _flashController;
  late final Animation<double> _flashIntensity;

  Color _activeFlashColor = _increaseGlowColor;

  @override
  void initState() {
    super.initState();
    _fromBalance = widget.balance;
    _toBalance = widget.balance;

    _flashController = AnimationController(
      vsync: this,
      duration: widget.flashDuration,
    );

    // Kısa sürede parlayıp yumuşakça sönen eğri
    _flashIntensity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 78,
      ),
    ]).animate(_flashController);
  }

  @override
  void didUpdateWidget(covariant AnimatedBalanceText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.balance - oldWidget.balance).abs() > 0.00001) {
      _fromBalance = oldWidget.balance;
      _toBalance = widget.balance;
      _activeFlashColor = widget.balance > oldWidget.balance
          ? _increaseGlowColor
          : _decreaseGlowColor;
      _flashController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _flashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = widget.style ??
        const TextStyle(
          fontFamily: 'monospace',
          fontSize: 25,
          fontWeight: FontWeight.bold,
          color: _defaultColor,
          letterSpacing: 0.8,
        );
    final baseColor = baseStyle.color ?? _defaultColor;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: _fromBalance, end: _toBalance),
      duration: widget.countDuration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return AnimatedBuilder(
          animation: _flashIntensity,
          builder: (context, _) {
            final intensity = _flashIntensity.value;
            final currentColor =
                Color.lerp(baseColor, _activeFlashColor, intensity) ??
                    baseColor;

            return Transform.scale(
              scale: 1.0 + (intensity * 0.035),
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  MoneyFormatter.format(animatedValue),
                  style: baseStyle.copyWith(
                    color: currentColor,
                    shadows: intensity > 0.01
                        ? [
                            Shadow(
                              color: _activeFlashColor
                                  .withValues(alpha: 0.85 * intensity),
                              blurRadius: 16 * intensity,
                            ),
                            Shadow(
                              color: _activeFlashColor
                                  .withValues(alpha: 0.45 * intensity),
                              blurRadius: 28 * intensity,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
