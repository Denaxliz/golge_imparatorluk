import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// "HAFTA ATLA >>" tıklandığında Gölge Postası açılmadan önce 0.8 saniyelik
/// gerilim ve atmosfer geçişi gösteren koyu tam ekran katman.
class WeekTransitionOverlay extends StatefulWidget {
  final int nextWeek;
  final bool hasRivalActivity;

  const WeekTransitionOverlay({
    super.key,
    required this.nextWeek,
    this.hasRivalActivity = true,
  });

  /// 0.8 saniyelik geçiş animasyonunu oynatır ve tamamlanınca kendiliğinden kapanır.
  static Future<void> play(
    BuildContext context, {
    required int nextWeek,
    bool hasRivalActivity = true,
  }) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Hafta Geçişi',
      barrierColor: Colors.black.withValues(alpha: 0.78),
      transitionDuration: const Duration(milliseconds: 140),
      pageBuilder: (_, _, _) => WeekTransitionOverlay(
        nextWeek: nextWeek,
        hasRivalActivity: hasRivalActivity,
      ),
      transitionBuilder: (_, animation, _, child) => FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }

  @override
  State<WeekTransitionOverlay> createState() => _WeekTransitionOverlayState();
}

class _WeekTransitionOverlayState extends State<WeekTransitionOverlay> {
  static const int _totalMs = 820;
  static const int _tickMs = 40;

  Timer? _timer;
  int _elapsedMs = 0;

  late final List<String> _statusLines;

  @override
  void initState() {
    super.initState();
    _statusLines = [
      'Hafta ${widget.nextWeek} işleniyor...',
      'Piyasa dalgalanıyor...',
      widget.hasRivalActivity
          ? 'Kuzgun Ailesi hamle yaptı...'
          : 'Gölge Postası baskıya giriyor...',
    ];

    _timer = Timer.periodic(const Duration(milliseconds: _tickMs), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _elapsedMs = (_elapsedMs + _tickMs).clamp(0, _totalMs);
      });
      if (_elapsedMs >= _totalMs) {
        timer.cancel();
        Navigator.of(context).pop();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_elapsedMs / _totalMs).clamp(0.0, 1.0);
    final stepIndex =
        (progress * _statusLines.length).floor().clamp(0, _statusLines.length - 1);
    final currentLine = _statusLines[stepIndex];

    return Material(
      color: Colors.transparent,
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          decoration: BoxDecoration(
            color: const Color(0xFF10131C),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.72),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.18),
                blurRadius: 22,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.hourglass_top_rounded,
                size: 26,
                color: Color(0xFFD4AF37),
              ),
              const SizedBox(height: 10),
              Text(
                'HAFTA ${widget.nextWeek}',
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 13,
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFD4AF37),
                ),
              ),
              const SizedBox(height: 8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 140),
                child: Text(
                  currentLine,
                  key: ValueKey<String>(currentLine),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  backgroundColor: const Color(0xFF232B3A),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFFD4AF37),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
