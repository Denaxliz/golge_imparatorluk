import 'package:material_ui/material_ui.dart';

/// Ekranın üzerinde yukarı doğru süzülerek kaybolan (slide up + fade out)
/// Overlay tabanlı anlık geri bildirim metinleri sistemi.
class FloatingFeedbackOverlay {
  static int _activeLane = 0;

  /// Ekranda yukarı süzülen bir geri bildirim metni gösterir.
  ///
  /// [text]: Gösterilecek metin (örn. "+65,63 TL", "-1.250,00 TL", "Sv.2!")
  /// [color]: Metin ve neon çerçeve rengi
  /// [icon]: İsteğe bağlı sol ikon
  /// [topOffset]: Ekranın üstünden başlangıç piksel mesafesi
  static void show(
    BuildContext context, {
    required String text,
    Color color = const Color(0xFF4ADE80),
    IconData? icon,
    double topOffset = 112,
    Duration duration = const Duration(milliseconds: 1250),
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    // Aynı anda birden fazla bildirim geldiğinde üst üste binmeyi önler.
    final lane = _activeLane % 4;
    _activeLane++;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _FloatingFeedbackToast(
        text: text,
        color: color,
        icon: icon,
        startTop: topOffset + (lane * 34.0),
        duration: duration,
        onComplete: () {
          if (entry.mounted) {
            entry.remove();
          }
          if (_activeLane > 0) {
            _activeLane--;
          }
        },
      ),
    );

    overlay.insert(entry);
  }
}

class _FloatingFeedbackToast extends StatefulWidget {
  final String text;
  final Color color;
  final IconData? icon;
  final double startTop;
  final Duration duration;
  final VoidCallback onComplete;

  const _FloatingFeedbackToast({
    required this.text,
    required this.color,
    this.icon,
    required this.startTop,
    required this.duration,
    required this.onComplete,
  });

  @override
  State<_FloatingFeedbackToast> createState() => _FloatingFeedbackToastState();
}

class _FloatingFeedbackToastState extends State<_FloatingFeedbackToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _translateY;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _opacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 16,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 48,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 36,
      ),
    ]).animate(_controller);

    _translateY = Tween<double>(begin: 8.0, end: -56.0)
        .chain(CurveTween(curve: Curves.easeOutCubic))
        .animate(_controller);

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.82, end: 1.06)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.06, end: 1.0),
        weight: 78,
      ),
    ]).animate(_controller);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: widget.startTop,
      left: 16,
      right: 16,
      child: IgnorePointer(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: _opacity.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, _translateY.value),
                  child: Transform.scale(
                    scale: _scale.value,
                    child: child,
                  ),
                ),
              );
            },
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E131D).withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: widget.color.withValues(alpha: 0.85),
                    width: 1.3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.45),
                      blurRadius: 14,
                      spreadRadius: 0.5,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, size: 14, color: widget.color),
                      const SizedBox(width: 5),
                    ],
                    Flexible(
                      child: Text(
                        widget.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          color: widget.color,
                          shadows: [
                            Shadow(
                              color: widget.color.withValues(alpha: 0.7),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
