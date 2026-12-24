import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/legacy_model.dart';

/// Hesap geneli Miras / New Game+ verilerini tüm kayıt slotlarından bağımsız olarak
/// SharedPreferences üzerinde saklayan servis.
class LegacyService {
  static const String _legacyKey = 'golge_imparatorluk_legacy_v1';

  const LegacyService();

  Future<LegacyModel> loadLegacy() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_legacyKey);
    if (raw == null || raw.isEmpty) return const LegacyModel();
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return LegacyModel.fromJson(decoded);
    } catch (_) {
      return const LegacyModel();
    }
  }

  Future<void> saveLegacy(LegacyModel legacy) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_legacyKey, jsonEncode(legacy.toJson()));
  }

  /// İmparatorluğu yeni nesle devreder, bir sonraki miras kademesini kaydeder ve döner.
  Future<LegacyModel> ascendNextGeneration(LegacyModel current) async {
    final upgraded = current.nextGeneration();
    await saveLegacy(upgraded);
    return upgraded;
  }
}
