import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mobil cihazlarda güvenli ve Ayarlar üzerinden açılıp kapatılabilen
/// dokunsal geri bildirim (HapticFeedback) yöneticisi.
class AppHaptics {
  static const String _prefKey = 'golge_imparatorluk_haptics_enabled_v1';
  static bool _enabled = true;

  static bool get enabled => _enabled;

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _enabled = prefs.getBool(_prefKey) ?? true;
    } catch (_) {
      _enabled = true;
    }
  }

  static Future<void> setEnabled(bool value) async {
    _enabled = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, value);
    } catch (_) {}
    if (value) {
      medium();
    }
  }

  static void light() {
    if (kIsWeb || !_enabled) return;
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static void medium() {
    if (kIsWeb || !_enabled) return;
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static void heavy() {
    if (kIsWeb || !_enabled) return;
    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  static void selection() {
    if (kIsWeb || !_enabled) return;
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}
  }
}

/// Tıklandığında hafifçe içeri basılma (`AnimatedScale` 0.97), `InkWell`
/// dalgalanması ve dokunsal geri bildirim (`HapticFeedback`) sunan modüler kart.
class TactileCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final Color? splashColor;
  final bool mediumHaptic;
  final double pressedScale;

  const TactileCard({
    super.key,
    required this.child,
    required this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.splashColor,
    this.mediumHaptic = false,
    this.pressedScale = 0.97,
  });

  @override
  State<TactileCard> createState() => _TactileCardState();
}

class _TactileCardState extends State<TactileCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value || !mounted) return;
    setState(() => _isPressed = value);
  }

  void _handleTap() {
    if (widget.onTap == null) return;
    if (widget.mediumHaptic) {
      AppHaptics.medium();
    } else {
      AppHaptics.light();
    }
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return AnimatedScale(
      scale: (_isPressed && enabled) ? widget.pressedScale : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        borderRadius: widget.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? _handleTap : null,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          borderRadius: widget.borderRadius,
          splashColor: widget.splashColor ??
              const Color(0xFFD4AF37).withValues(alpha: 0.22),
          highlightColor: Colors.white.withValues(alpha: 0.06),
          child: widget.child,
        ),
      ),
    );
  }
}
