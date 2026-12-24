import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/localization_service.dart';

/// Oyunun seçilebilir zorluk seviyesi (Standart / Acımasız).
/// Mevcut oyun modlarından (Standart, Karanlık, Sonsuz, Sandbox) bağımsız
/// olarak Profil/Ayarlar veya Yeni Oyun ekranından anında değiştirilebilir.
enum GameDifficulty {
  standard,
  ruthless,
}

extension GameDifficultyExtension on GameDifficulty {
  String get storageKey => this == GameDifficulty.ruthless ? 'ruthless' : 'standard';

  static GameDifficulty fromStorageKey(String? key) {
    if (key == 'ruthless') return GameDifficulty.ruthless;
    return GameDifficulty.standard;
  }

  String get label {
    final en = LocalizationService.instance.isEnglish;
    if (this == GameDifficulty.ruthless) {
      return en ? 'Ruthless' : 'Acımasız';
    }
    return en ? 'Standard' : 'Standart';
  }

  String get description {
    final en = LocalizationService.instance.isEnglish;
    if (this == GameDifficulty.ruthless) {
      return en
          ? 'Kuzgun strikes more aggressively, +25% crisis frequency, harsher loyalty decay.'
          : 'Kuzgunlar daha agresif, %25 daha sık kriz ve daha sert sadakat düşüşü.';
    }
    return en
        ? 'Balanced crisis frequency, rival pressure, and income progression.'
        : 'Normal kriz sıklığı, dengeli gelir ve standart rakip baskısı.';
  }

  Color get accentColor => this == GameDifficulty.ruthless
      ? const Color(0xFFFF4D4F)
      : const Color(0xFFD4AF37);

  IconData get icon => this == GameDifficulty.ruthless
      ? Icons.whatshot_rounded
      : Icons.shield_outlined;

  /// Kriz tetiklenme olasılığı çarpanı (Acımasız: +%25 daha sık kriz).
  double get crisisFrequencyMultiplier =>
      this == GameDifficulty.ruthless ? 1.25 : 1.0;

  /// Kriz maddi/radar ceza çarpanı.
  double get crisisPenaltyMultiplier =>
      this == GameDifficulty.ruthless ? 1.20 : 1.0;

  /// Kuzgun Ailesi haftalık agresiflik bonusu.
  double get rivalAggressionBonus =>
      this == GameDifficulty.ruthless ? 0.18 : 0.0;

  /// Haftalık sadakat (kişi & kurmay) aşınma çarpanı.
  double get loyaltyDecayMultiplier =>
      this == GameDifficulty.ruthless ? 1.50 : 1.0;
}

/// Seçili zorluk tercihini SharedPreferences üzerinde kalıcı olarak saklar.
class DifficultyService {
  static const String _prefKey = 'golge_imparatorluk_difficulty_v1';

  Future<GameDifficulty> loadDifficulty() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return GameDifficultyExtension.fromStorageKey(prefs.getString(_prefKey));
    } catch (_) {
      return GameDifficulty.standard;
    }
  }

  Future<void> saveDifficulty(GameDifficulty difficulty) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, difficulty.storageKey);
    } catch (_) {}
  }
}
