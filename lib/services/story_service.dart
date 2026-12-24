import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/story_chapters_seed.dart';
import '../models/story_chapter_model.dart';

/// İnteraktif hikâye bölümlerinin tetiklenme şartlarını denetleyen
/// ve ilerlemeyi SharedPreferences ile (çoklu slot destekli) yöneten servis.
class StoryService {
  static const String _defaultStorageKey = 'golge_imparatorluk_story_v1';

  const StoryService();

  /// Mevcut oyun durumuna göre sıradaki tamamlanmamış ve şartı sağlanmış bölümü döner.
  StoryChapterModel? findNextEligibleChapter({
    required List<CompletedStoryRecord> completedRecords,
    required int rankTier,
    required int ownedPropertiesCount,
    required int ownedLuxuryCount,
    required int totalPrestige,
    required int week,
    required int recruitedContactsCount,
    required int conqueredRegionsCount,
  }) {
    final completedIds = completedRecords.map((r) => r.chapterId).toSet();

    for (final chapter in StoryChaptersSeed.allChapters) {
      if (completedIds.contains(chapter.id)) continue;

      final unlocked = _isChapterUnlocked(
        chapterNumber: chapter.chapterNumber,
        rankTier: rankTier,
        ownedPropertiesCount: ownedPropertiesCount,
        ownedLuxuryCount: ownedLuxuryCount,
        totalPrestige: totalPrestige,
        week: week,
        recruitedContactsCount: recruitedContactsCount,
        conqueredRegionsCount: conqueredRegionsCount,
      );

      if (unlocked) {
        return chapter;
      }
    }
    return null;
  }

  bool _isChapterUnlocked({
    required int chapterNumber,
    required int rankTier,
    required int ownedPropertiesCount,
    required int ownedLuxuryCount,
    required int totalPrestige,
    required int week,
    required int recruitedContactsCount,
    required int conqueredRegionsCount,
  }) {
    switch (chapterNumber) {
      case 1:
        // Bölüm 1: "İlk Çatlak" -> Mahalle Baronu rütbesi (tier >= 1) veya >= 3 mülk
        return rankTier >= 1 || ownedPropertiesCount >= 3;
      case 2:
        // Bölüm 2: "Işıklar Altında" -> En az 1 lüks varlık veya Prestij >= 40
        return ownedLuxuryCount >= 1 || totalPrestige >= 40;
      case 3:
        // Bölüm 3: "Köstebek Kokusu" -> Hafta >= 10 veya >= 2 bağlı kişi
        return week >= 10 || recruitedContactsCount >= 2;
      case 4:
        // Bölüm 4: "Büyük Pazarlık" -> Bölge Ağı / Gölge Kurul rütbesi (tier >= 2) veya >= 2 bölge
        return rankTier >= 2 || conqueredRegionsCount >= 2;
      case 5:
        // Bölüm 5: "Şehrin Sahibi" -> İmparator rütbesi (tier >= 4) veya Prestij >= 250
        return rankTier >= 4 || totalPrestige >= 250;
      default:
        return false;
    }
  }

  Future<List<CompletedStoryRecord>> loadRecords({String? slotKey}) async {
    final prefs = await SharedPreferences.getInstance();
    final key = slotKey != null ? '${_defaultStorageKey}_$slotKey' : _defaultStorageKey;
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CompletedStoryRecord.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveRecords(
    List<CompletedStoryRecord> records, {
    String? slotKey,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = slotKey != null ? '${_defaultStorageKey}_$slotKey' : _defaultStorageKey;
    await prefs.setString(
      key,
      jsonEncode(records.map((r) => r.toJson()).toList()),
    );
  }

  Future<void> clearRecords({String? slotKey}) async {
    final prefs = await SharedPreferences.getInstance();
    final key = slotKey != null ? '${_defaultStorageKey}_$slotKey' : _defaultStorageKey;
    await prefs.remove(key);
  }
}
