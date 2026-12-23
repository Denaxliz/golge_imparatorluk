import 'package:material_ui/material_ui.dart';

/// Devlet Radarı %70 ve üzerine çıktığında veya aktif Kriz ekranındayken
/// ekran kenarlarında dikkat dağıtmayan, hafif kırmızı nabız/uyarı çerçevesi
/// gösteren IgnorePointer korumalı katman.
class DangerVignetteOverlay extends StatefulWidget {
  final bool isHighRadar;
  final bool isCrisisActive;

  const DangerVignetteOverlay({
    super.key,
    required this.isHighRadar,
    required this.isCrisisActive,
  });

  @override
  State<DangerVignetteOverlay> createState() => _DangerVignetteOverlayState();
}

class _DangerVignetteOverlayState extends State<DangerVignetteOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulse;

  bool get _isActive => widget.isHighRadar || widget.isCrisisActive;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1650),
    );
    _pulse = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
    if (_isActive) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant DangerVignetteOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isActive && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!_isActive && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isActive) return const SizedBox.shrink();

    // Yüksek radarda nabız biraz daha belirgin; yalnızca kriz ekranında daha yumuşak.
    final baseIntensity = widget.isHighRadar ? 1.0 : 0.62;

    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) {
            final t = _pulse.value;
            final edgeAlpha = (0.08 + (t * 0.14)) * baseIntensity;
            final borderAlpha = (0.28 + (t * 0.34)) * baseIntensity;
            const dangerRed = Color(0xFFFF3B3F);

            return Stack(
              fit: StackFit.expand,
              children: [
                // 4 kenardan merkeze yumuşak sönen kırmızı uyarı gölgesi
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.92,
                      colors: [
                        Colors.transparent,
                        Colors.transparent,
                        dangerRed.withValues(alpha: edgeAlpha),
                      ],
                      stops: const [0.0, 0.72, 1.0],
                    ),
                  ),
                ),
                // İnce, hafif parlayan kenar alarm çerçevesi
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: dangerRed.withValues(alpha: borderAlpha),
                      width: widget.isHighRadar ? 2.4 : 1.6,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
