import 'dart:convert';
import 'dart:typed_data';
import '../../services/photo_moderation_service.dart';

/// Oyuncunun 3 profil fotoğrafı slotundan birini temsil eder.
class ProfilePhotoSlotModel {
  static const int totalSlots = 3;
  static const Duration deleteCooldown = Duration(hours: 24);

  final int slotIndex;
  final String? imageBase64;
  final PhotoModerationStatus moderationStatus;
  final String? moderationNote;
  final DateTime? uploadedAt;
  final DateTime? lockedUntil;

  const ProfilePhotoSlotModel({
    required this.slotIndex,
    this.imageBase64,
    this.moderationStatus = PhotoModerationStatus.none,
    this.moderationNote,
    this.uploadedAt,
    this.lockedUntil,
  });

  /// Slotta yüklü bir fotoğraf olup olmadığını döner.
  bool get hasPhoto => imageBase64 != null && imageBase64!.isNotEmpty;

  /// Belirtilen anda slotun 24 saatlik bekleme kilidinde olup olmadığını döner.
  bool isLockedAt(DateTime now) {
    return lockedUntil != null && now.isBefore(lockedUntil!);
  }

  /// Şu anda slotun kilitli olup olmadığını döner.
  bool get isLocked => isLockedAt(DateTime.now());

  /// Kalan kilit süresini döner; kilitli değilse [Duration.zero] döner.
  Duration remainingLockAt(DateTime now) {
    if (!isLockedAt(now)) return Duration.zero;
    return lockedUntil!.difference(now);
  }

  /// Base64 fotoğraf verisini bellek içi baytlara çevirir (Web + Mobil uyumlu).
  Uint8List? decodeBytes() {
    if (!hasPhoto) return null;
    try {
      return base64Decode(imageBase64!);
    } catch (_) {
      return null;
    }
  }

  /// Fotoğrafı siler ve slotu 24 saat boyunca yeni yüklemeye kilitler.
  ProfilePhotoSlotModel deletedWithCooldown({DateTime? now}) {
    final current = now ?? DateTime.now();
    return ProfilePhotoSlotModel(
      slotIndex: slotIndex,
      imageBase64: null,
      moderationStatus: PhotoModerationStatus.locked,
      moderationNote: 'Fotoğraf silindiği için 24 saat boyunca kilitlendi.',
      uploadedAt: null,
      lockedUntil: current.add(deleteCooldown),
    );
  }

  /// Süresi dolmuş kilit bilgisini temizler.
  ProfilePhotoSlotModel clearExpiredLock({DateTime? now}) {
    final current = now ?? DateTime.now();
    if (lockedUntil != null && !isLockedAt(current)) {
      return ProfilePhotoSlotModel(
        slotIndex: slotIndex,
        imageBase64: imageBase64,
        moderationStatus: moderationStatus == PhotoModerationStatus.locked
            ? PhotoModerationStatus.none
            : moderationStatus,
        moderationNote: moderationStatus == PhotoModerationStatus.locked
            ? null
            : moderationNote,
        uploadedAt: uploadedAt,
        lockedUntil: null,
      );
    }
    return this;
  }

  Map<String, dynamic> toJson() => {
        'slotIndex': slotIndex,
        'imageBase64': imageBase64,
        'moderationStatus': moderationStatus.storageKey,
        'moderationNote': moderationNote,
        'uploadedAt': uploadedAt?.toIso8601String(),
        'lockedUntil': lockedUntil?.toIso8601String(),
      };

  factory ProfilePhotoSlotModel.fromJson(
    Map<String, dynamic> json,
    int fallbackIndex,
  ) {
    final rawUploadedAt = json['uploadedAt'] as String?;
    final rawLockedUntil = json['lockedUntil'] as String?;

    return ProfilePhotoSlotModel(
      slotIndex: (json['slotIndex'] as num?)?.toInt() ?? fallbackIndex,
      imageBase64: json['imageBase64'] as String?,
      moderationStatus: PhotoModerationStatusExtension.fromStorageKey(
        json['moderationStatus'] as String?,
      ),
      moderationNote: json['moderationNote'] as String?,
      uploadedAt: rawUploadedAt != null ? DateTime.tryParse(rawUploadedAt) : null,
      lockedUntil: rawLockedUntil != null ? DateTime.tryParse(rawLockedUntil) : null,
    );
  }

  /// Başlangıç için 3 boş slot listesi oluşturur.
  static List<ProfilePhotoSlotModel> createEmptySlots() {
    return List<ProfilePhotoSlotModel>.generate(
      totalSlots,
      (index) => ProfilePhotoSlotModel(slotIndex: index),
    );
  }
}
