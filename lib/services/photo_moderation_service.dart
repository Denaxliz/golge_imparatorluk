import 'dart:typed_data';

/// Yüklenen profil fotoğraflarının ve slotların moderasyon / kilit durumlarını temsil eder.
enum PhotoModerationStatus {
  none,
  pending,
  approved,
  rejected,
  locked,
}

extension PhotoModerationStatusExtension on PhotoModerationStatus {
  /// Kullanıcıya gösterilecek Türkçe durum etiketi.
  String get labelTr {
    switch (this) {
      case PhotoModerationStatus.none:
        return '';
      case PhotoModerationStatus.pending:
        return 'İnceleniyor';
      case PhotoModerationStatus.approved:
        return 'Onaylandı';
      case PhotoModerationStatus.rejected:
        return 'Reddedildi';
      case PhotoModerationStatus.locked:
        return '24 Saat Kilitli';
    }
  }

  /// Yerel depolama (SharedPreferences) için sabit anahtar.
  String get storageKey {
    switch (this) {
      case PhotoModerationStatus.none:
        return 'none';
      case PhotoModerationStatus.pending:
        return 'pending';
      case PhotoModerationStatus.approved:
        return 'approved';
      case PhotoModerationStatus.rejected:
        return 'rejected';
      case PhotoModerationStatus.locked:
        return 'locked';
    }
  }

  static PhotoModerationStatus fromStorageKey(String? key) {
    switch (key) {
      case 'pending':
        return PhotoModerationStatus.pending;
      case 'approved':
        return PhotoModerationStatus.approved;
      case 'rejected':
        return PhotoModerationStatus.rejected;
      case 'locked':
        return PhotoModerationStatus.locked;
      default:
        return PhotoModerationStatus.none;
    }
  }
}

/// Moderasyon kontrolünün sonucunu taşır.
class PhotoModerationResult {
  final PhotoModerationStatus status;
  final String message;
  final DateTime checkedAt;

  const PhotoModerationResult({
    required this.status,
    required this.message,
    required this.checkedAt,
  });
}

/// İleride sunucu veya Google SafeSearch gibi servislere bağlanmak için
/// uygulanabilecek moderasyon sağlayıcı arayüzü.
abstract class PhotoModerationProvider {
  Future<PhotoModerationResult> moderatePhoto({
    required int slotIndex,
    required Uint8List imageBytes,
    String? fileName,
  });
}

/// Sunucu bağlantısı olmadan yerel modda çalışan varsayılan moderasyon sağlayıcısı.
/// Temel dosya boyutu doğrulaması yapar ve geçerli fotoğrafları "İnceleniyor"
/// durumuna alır.
class LocalPhotoModerationProvider implements PhotoModerationProvider {
  static const int maxAllowedBytes = 3 * 1024 * 1024; // 3 MB

  const LocalPhotoModerationProvider();

  @override
  Future<PhotoModerationResult> moderatePhoto({
    required int slotIndex,
    required Uint8List imageBytes,
    String? fileName,
  }) async {
    final now = DateTime.now();

    if (imageBytes.isEmpty) {
      return PhotoModerationResult(
        status: PhotoModerationStatus.rejected,
        message: 'Geçersiz veya boş görsel dosyası.',
        checkedAt: now,
      );
    }

    if (imageBytes.lengthInBytes > maxAllowedBytes) {
      return PhotoModerationResult(
        status: PhotoModerationStatus.rejected,
        message: 'Görsel boyutu çok yüksek. Daha küçük bir fotoğraf seçin.',
        checkedAt: now,
      );
    }

    // Yerel mod: Yüklenen fotoğraf sunucu/SafeSearch kontrolü bekler şekilde işaretlenir.
    return PhotoModerationResult(
      status: PhotoModerationStatus.pending,
      message: 'Fotoğraf moderasyon sırasına alındı (İnceleniyor).',
      checkedAt: now,
    );
  }
}

/// Profil fotoğrafı moderasyon ve kilit durumlarını yöneten servis.
/// İleride uzaktaki API veya SafeSearch sağlayıcısı [provider] parametresiyle
/// bu servise enjekte edilebilir.
class PhotoModerationService {
  final PhotoModerationProvider provider;

  const PhotoModerationService({
    this.provider = const LocalPhotoModerationProvider(),
  });

  /// Yüklenen fotoğrafı moderasyon sürecine gönderir.
  Future<PhotoModerationResult> submitPhoto({
    required int slotIndex,
    required Uint8List imageBytes,
    String? fileName,
  }) {
    return provider.moderatePhoto(
      slotIndex: slotIndex,
      imageBytes: imageBytes,
      fileName: fileName,
    );
  }

  /// Slotun mevcut etkin durumunu ("İnceleniyor", "Onaylandı", "Reddedildi", "24 Saat Kilitli") çözer.
  PhotoModerationStatus resolveEffectiveStatus({
    required bool hasPhoto,
    required bool isLocked,
    required PhotoModerationStatus storedStatus,
  }) {
    if (isLocked) return PhotoModerationStatus.locked;
    if (!hasPhoto) return PhotoModerationStatus.none;
    if (storedStatus == PhotoModerationStatus.none ||
        storedStatus == PhotoModerationStatus.locked) {
      return PhotoModerationStatus.pending;
    }
    return storedStatus;
  }

  /// İleride sunucu tarafındaki moderasyon durumunu sorgulamak için ayrılmış metot.
  Future<PhotoModerationStatus> fetchRemoteStatus({
    required int slotIndex,
    required PhotoModerationStatus currentStatus,
  }) async {
    return currentStatus;
  }
}
