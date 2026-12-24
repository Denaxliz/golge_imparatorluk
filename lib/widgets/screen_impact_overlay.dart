import 'dart:math';
import 'package:material_ui/material_ui.dart';

/// Kritik oyun anlarında (cezaevi, kriz, büyük sabotaj, ihale zaferi)
/// hafif sarsıntı ve kenar/ekran parlaması (flash) üreten denetleyici.
class ScreenImpactController extends ChangeNotifier {
  Color _flashColor = const Color(0xFFD4AF37);
  double _shakeIntensity = 0.0;
  int _triggerId = 0;

  Color get flashColor => _flashColor;
  double get shakeIntensity => _shakeIntensity;
  int get triggerId => _triggerId;

  /// Kırmızı uyarı parlaması + hafif sarsıntı (kriz, cezaevi, sabotaj).
  void triggerDanger({double intensity = 6.0}) {
    _flashColor = const Color(0xFFFF4D4F);
    _shakeIntensity = intensity;
    _triggerId++;
    notifyListeners();
  }

  /// Altın / yeşil başarı parlaması (ihale kazanımı, müzayede zaferi, rütbe).
  void triggerTriumph({Color color = const Color(0xFFD4AF37)}) {
    _flashColor = color;
    _shakeIntensity = 2.5;
    _triggerId++;
    notifyListeners();
  }
}

/// Ana oyun ekranını saran, tıklamaları engellemeden sarsıntı ve kısa flash efekti veren bileşen.
class ScreenImpactWrapper extends StatefulWidget {
  final ScreenImpactController controller;
  final Widget child;

  const ScreenImpactWrapper({
    super.key,
    required this.controller,
    required this.child,
  });

  @override
  State<ScreenImpactWrapper> createState() => _ScreenImpactWrapperState();
}

class _ScreenImpactWrapperState extends State<ScreenImpactWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    widget.controller.addListener(_onTrigger);
  }

  @override
  void didUpdateWidget(covariant ScreenImpactWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTrigger);
      widget.controller.addListener(_onTrigger);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTrigger);
    _anim.dispose();
    super.dispose();
  }

  void _onTrigger() {
    if (!mounted) return;
    _anim.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      child: widget.child,
      builder: (context, child) {
        final t = _anim.value;
        if (!_anim.isAnimating && t == 0.0) {
          return child!;
        }
        final decay = (1.0 - t).clamp(0.0, 1.0);
        final dx = sin(t * pi * 6) * widget.controller.shakeIntensity * decay;
        final dy = cos(t * pi * 4) *
            (widget.controller.shakeIntensity * 0.35) *
            decay;
        final flashAlpha = (sin(t * pi) * 0.24).clamp(0.0, 0.24);

        return Stack(
          children: [
            Transform.translate(
              offset: Offset(dx, dy),
              child: child,
            ),
            if (flashAlpha > 0.005)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: widget.controller.flashColor
                            .withValues(alpha: (flashAlpha * 2.4).clamp(0.0, 0.7)),
                        width: 4,
                      ),
                      color: widget.controller.flashColor
                          .withValues(alpha: flashAlpha * 0.45),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
