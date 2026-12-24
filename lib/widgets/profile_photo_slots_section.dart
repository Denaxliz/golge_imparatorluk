import 'dart:async';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../data/models/profile_photo_slot_model.dart';
import '../services/localization_service.dart';
import '../services/photo_moderation_service.dart';

/// Oyuncunun 3 profil fotoğrafı slotunu, moderasyon etiketlerini ve
/// fotoğraf silme sonrası 24 saatlik geri sayım kilidini yöneten bileşen.
class ProfilePhotoSlotsSection extends StatefulWidget {
  final List<ProfilePhotoSlotModel> slots;
  final bool isBusy;
  final void Function(int slotIndex) onPickPhoto;
  final void Function(int slotIndex) onDeletePhoto;
  final VoidCallback? onLockExpired;

  const ProfilePhotoSlotsSection({
    super.key,
    required this.slots,
    required this.isBusy,
    required this.onPickPhoto,
    required this.onDeletePhoto,
    this.onLockExpired,
  });

  @override
  State<ProfilePhotoSlotsSection> createState() =>
      _ProfilePhotoSlotsSectionState();
}

class _ProfilePhotoSlotsSectionState extends State<ProfilePhotoSlotsSection> {
  Timer? _countdownTimer;
  DateTime _now = DateTime.now();

  final PhotoModerationService _moderationService =
      const PhotoModerationService();

  /// Base64 verisinin her saniye tekrar çözülmesini önlemek için bellek önbelleği.
  final Map<int, String?> _cachedBase64 = {};
  final Map<int, Uint8List?> _cachedBytes = {};

  @override
  void initState() {
    super.initState();
    _syncByteCache();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant ProfilePhotoSlotsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    _now = DateTime.now();
    _syncByteCache();
    _syncTimer();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _syncByteCache() {
    for (final slot in widget.slots) {
      if (_cachedBase64[slot.slotIndex] != slot.imageBase64) {
        _cachedBase64[slot.slotIndex] = slot.imageBase64;
        _cachedBytes[slot.slotIndex] = slot.decodeBytes();
      }
    }
  }

  void _syncTimer() {
    final hasAnyLock = widget.slots.any((s) => s.isLockedAt(_now));
    if (hasAnyLock && _countdownTimer == null) {
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        final current = DateTime.now();
        final hadLockBefore = widget.slots.any((s) => s.isLockedAt(_now));
        final stillHasLock = widget.slots.any((s) => s.isLockedAt(current));

        setState(() {
          _now = current;
        });

        if (hadLockBefore && !stillHasLock) {
          _countdownTimer?.cancel();
          _countdownTimer = null;
          widget.onLockExpired?.call();
        }
      });
    } else if (!hasAnyLock && _countdownTimer != null) {
      _countdownTimer?.cancel();
      _countdownTimer = null;
    }
  }

  String _formatDuration(Duration duration) {
    final safe = duration.isNegative ? Duration.zero : duration;
    final hours = safe.inHours.toString().padLeft(2, '0');
    final minutes = (safe.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (safe.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  Future<void> _confirmDelete(ProfilePhotoSlotModel slot) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161A22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFF2B3242)),
        ),
        title: const Text(
          'Fotoğrafı Sil',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          '${slot.slotIndex + 1}. slottaki fotoğrafı silerseniz bu slot 24 saat boyunca kilitlenir ve süre dolmadan yeni fotoğraf yükleyemezsiniz. Devam etmek istiyor musunuz?',
          style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC0392B),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Sil ve Kilitle',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      widget.onDeletePhoto(slot.slotIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  loc.t('photo_slots_header'),
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.1,
                    color: Color(0xFFD4AF37),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (widget.isBusy)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFFD4AF37),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            loc.t('photo_slots_desc'),
            style: const TextStyle(fontSize: 11, color: Colors.white54, height: 1.4),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final useVerticalLayout = constraints.maxWidth < 310;
              if (useVerticalLayout) {
                return Column(
                  children: [
                    for (int i = 0; i < widget.slots.length; i++) ...[
                      _buildSlotCard(widget.slots[i]),
                      if (i < widget.slots.length - 1) const SizedBox(height: 10),
                    ],
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < widget.slots.length; i++) ...[
                    Expanded(child: _buildSlotCard(widget.slots[i])),
                    if (i < widget.slots.length - 1) const SizedBox(width: 8),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSlotCard(ProfilePhotoSlotModel slot) {
    final loc = LocalizationService.instance;
    final isLocked = slot.isLockedAt(_now);
    final remaining = slot.remainingLockAt(_now);
    final bytes = _cachedBytes[slot.slotIndex];
    final hasValidPhoto = slot.hasPhoto && bytes != null;
    final effectiveStatus = _moderationService.resolveEffectiveStatus(
      hasPhoto: hasValidPhoto,
      isLocked: isLocked,
      storedStatus: slot.moderationStatus,
    );

    Color borderColor = const Color(0xFF283040);
    if (effectiveStatus != PhotoModerationStatus.none) {
      borderColor = _statusColor(effectiveStatus).withValues(alpha: 0.7);
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF10131A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            loc.tf('photo_slot_title', {'num': '${slot.slotIndex + 1}'}),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 6),
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: _buildSlotVisual(
                slot: slot,
                bytes: bytes,
                hasValidPhoto: hasValidPhoto,
                isLocked: isLocked,
                remaining: remaining,
              ),
            ),
          ),
          const SizedBox(height: 7),
          if (hasValidPhoto)
            _buildStatusBadge(effectiveStatus)
          else if (isLocked)
            _buildStatusBadge(PhotoModerationStatus.locked)
          else
            Text(
              loc.t('photo_empty_slot'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: Colors.white38),
            ),
          const SizedBox(height: 7),
          SizedBox(
            height: 30,
            child: hasValidPhoto
                ? OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFE74C3C),
                      side: BorderSide(
                        color: const Color(0xFFE74C3C).withValues(alpha: 0.6),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    onPressed: widget.isBusy ? null : () => _confirmDelete(slot),
                    child: Text(
                      loc.t('photo_delete'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isLocked
                          ? const Color(0xFF232834)
                          : const Color(0xFFD4AF37),
                      foregroundColor: isLocked ? Colors.white38 : Colors.black,
                      disabledBackgroundColor: const Color(0xFF232834),
                      disabledForegroundColor: Colors.white38,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    onPressed: (isLocked || widget.isBusy)
                        ? null
                        : () => widget.onPickPhoto(slot.slotIndex),
                    child: Text(
                      isLocked ? loc.t('photo_locked') : loc.t('photo_upload'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotVisual({
    required ProfilePhotoSlotModel slot,
    required Uint8List? bytes,
    required bool hasValidPhoto,
    required bool isLocked,
    required Duration remaining,
  }) {
    if (hasValidPhoto && bytes != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(
            bytes,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.35),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (isLocked) {
      return Container(
        color: const Color(0xFF1A151B),
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock_clock_outlined,
              size: 24,
              color: Color(0xFFE74C3C),
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _formatDuration(remaining),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: Color(0xFFE74C3C),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.isBusy ? null : () => widget.onPickPhoto(slot.slotIndex),
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1B212E),
                Color(0xFF121620),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add_a_photo_outlined,
                size: 24,
                color: Color(0xFFD4AF37),
              ),
              const SizedBox(height: 4),
              Text(
                LocalizationService.instance.t('photo_label'),
                style: const TextStyle(fontSize: 9, color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(PhotoModerationStatus status) {
    final color = _statusColor(status);
    final icon = _statusIcon(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              status.labelTr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(PhotoModerationStatus status) {
    switch (status) {
      case PhotoModerationStatus.pending:
        return const Color(0xFFF39C12);
      case PhotoModerationStatus.approved:
        return const Color(0xFF4ADE80);
      case PhotoModerationStatus.rejected:
        return const Color(0xFFE74C3C);
      case PhotoModerationStatus.locked:
        return const Color(0xFFE74C3C);
      case PhotoModerationStatus.none:
        return Colors.white54;
    }
  }

  IconData _statusIcon(PhotoModerationStatus status) {
    switch (status) {
      case PhotoModerationStatus.pending:
        return Icons.hourglass_top_rounded;
      case PhotoModerationStatus.approved:
        return Icons.verified_outlined;
      case PhotoModerationStatus.rejected:
        return Icons.block_rounded;
      case PhotoModerationStatus.locked:
        return Icons.lock_clock_outlined;
      case PhotoModerationStatus.none:
        return Icons.info_outline;
    }
  }
}
