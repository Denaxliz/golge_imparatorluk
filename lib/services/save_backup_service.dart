import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Oyun kaydını (JSON) Base64 yedek koduna dönüştüren ve yedek kodunu
/// doğrulayarak geri yükleyen servis.
class SaveBackupService {
  static const String codePrefix = 'GI-SAVE1:';
  static const String _defaultSaveKey = 'golge_imparatorluk_save_v1';
  static const int maxBackupLength = 512 * 1024; // 512 KB güvenlik sınırı

  /// Aktif kayıt slotundaki JSON verisini Base64 koduna çevirir.
  Future<String?> exportActiveSaveCode({String? slotKey}) async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(slotKey ?? _defaultSaveKey);
    if (rawJson == null || rawJson.isEmpty) return null;

    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) return null;

    final envelope = <String, dynamic>{
      'v': 1,
      'app': 'golge_imparatorluk',
      'ts': DateTime.now().toIso8601String(),
      'save': decoded,
    };
    final bytes = utf8.encode(jsonEncode(envelope));
    return '$codePrefix${base64Encode(bytes)}';
  }

  /// Yapıştırılan Base64 kodunu doğrular ve kayıt haritasını döner.
  /// Geçersiz veya bozuk kodlarda açıklayıcı hata mesajı fırlatır.
  Map<String, dynamic> decodeBackupCode(String rawInput) {
    final trimmed = rawInput.trim().replaceAll(RegExp(r'\s+'), '');
    if (trimmed.isEmpty) {
      throw const FormatException('Kayıt kodu boş olamaz.');
    }
    if (trimmed.length > maxBackupLength) {
      throw const FormatException(
        'Kayıt kodu izin verilen maksimum boyutu aşıyor.',
      );
    }

    final base64Part = trimmed.startsWith(codePrefix)
        ? trimmed.substring(codePrefix.length)
        : trimmed;

    final List<int> bytes;
    try {
      bytes = base64Decode(base64Part);
    } catch (_) {
      throw const FormatException('Geçersiz Base64 kayıt kodu.');
    }

    final dynamic parsed;
    try {
      parsed = jsonDecode(utf8.decode(bytes));
    } catch (_) {
      throw const FormatException('Kayıt kodu çözümlenemedi (bozuk veri).');
    }

    if (parsed is! Map<String, dynamic>) {
      throw const FormatException('Kayıt formatı tanınmadı.');
    }
    if (parsed.containsKey('app') && parsed['app'] != 'golge_imparatorluk') {
      throw const FormatException('Bu kayıt kodu farklı bir uygulamaya ait.');
    }

    final dynamic payload =
        parsed['save'] is Map<String, dynamic> ? parsed['save'] : parsed;
    if (payload is! Map<String, dynamic> ||
        !payload.containsKey('week') ||
        !payload.containsKey('balance')) {
      throw const FormatException(
        'Eksik veya uyumsuz Gölge İmparatorluk kayıt verisi.',
      );
    }

    final rawWeek = payload['week'];
    final rawBalance = payload['balance'];
    if (rawWeek is! num || !rawWeek.isFinite || rawWeek < 1) {
      throw const FormatException('Kayıt içindeki hafta değeri geçersiz.');
    }
    if (rawBalance is! num || !rawBalance.isFinite || rawBalance < 0) {
      throw const FormatException('Kayıt içindeki bakiye değeri geçersiz.');
    }
    return payload;
  }

  /// Doğrulanmış kayıt haritasını SharedPreferences'a yazar.
  Future<void> writeRestoredSave(
    Map<String, dynamic> saveData, {
    String? slotKey,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(slotKey ?? _defaultSaveKey, jsonEncode(saveData));
  }
}
