import 'package:material_ui/material_ui.dart';
import '../models/game_mode_model.dart';
import '../services/localization_service.dart';

/// Kilitli bir Oyun Modu / Zorluk kartına tıklandığında açılan bilgilendirme
/// ve VIP / Destekçi Paketi yönlendirme penceresi.
class ModeLockedDialog extends StatelessWidget {
  final GameMode mode;
  final ModeUnlockProgress unlockProgress;
  final VoidCallback? onOpenVipStore;

  const ModeLockedDialog({
    super.key,
    required this.mode,
    required this.unlockProgress,
    this.onOpenVipStore,
  });

  static Future<void> show(
    BuildContext context, {
    required GameMode mode,
    required ModeUnlockProgress unlockProgress,
    VoidCallback? onOpenVipStore,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => ModeLockedDialog(
        mode: mode,
        unlockProgress: unlockProgress,
        onOpenVipStore: onOpenVipStore,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final accent = mode.accentColor;

    return Dialog(
      backgroundColor: const Color(0xFF10141D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.72),
          width: 1.3,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: accent.withValues(alpha: 0.7)),
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      size: 21,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.t('mode_lock_modal_title'),
                          style: const TextStyle(
                            fontSize: 9.5,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                        Text(
                          mode.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      size: 13,
                      color: Color(0xFFD4AF37),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        unlockProgress.lockBadgeLabel(mode),
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFF3E5AB),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                unlockProgress.lockDetailMessage(mode),
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              if (onOpenVipStore != null) ...[
                SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4AF37),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      onOpenVipStore!();
                    },
                    icon: const Icon(
                      Icons.workspace_premium_rounded,
                      size: 17,
                    ),
                    label: Text(
                      loc.t('mode_lock_vip_btn'),
                      style: const TextStyle(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Color(0xFF333C4F)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(loc.t('close')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
