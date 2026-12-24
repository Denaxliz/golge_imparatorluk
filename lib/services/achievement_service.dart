import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/asset_model.dart';
import '../data/models/contact_model.dart';
import '../data/models/region_model.dart';
import '../models/achievement_model.dart';
import 'localization_service.dart';

/// Görev ve başarımların ilerleme değerlendirmesini ve SharedPreferences
/// kayıt/yükleme işlemlerini yöneten servis.
class AchievementService {
  static const String _storageKey = 'golge_imparatorluk_achievements_v1';

  Future<AchievementProgressState> loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return const AchievementProgressState();
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return AchievementProgressState.fromJson(decoded);
    } catch (_) {
      return const AchievementProgressState();
    }
  }

  Future<void> saveState(AchievementProgressState state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(state.toJson()));
  }

  Future<void> clearState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  /// Mevcut oyun verilerine göre görev listesini oluşturur ve yeni tamamlanan
  /// görevleri kalıcı [completedIds] kümesine ekler.
  ({List<AchievementModel> achievements, AchievementProgressState updatedState})
      evaluate({
    required AchievementProgressState state,
    required List<RegionModel> regions,
    required List<AssetModel> assets,
    required List<ContactModel> contacts,
  }) {
    final completed = Set<String>.from(state.completedIds);
    final claimed = Set<String>.from(state.claimedIds);

    // 1. Altın kontrolü (eski kayıtlarda elde altın varsa otomatik algıla)
    final ownsGoldNow = assets.any(
      (a) => (a.id == 'gold_kg' || a.id == 'gold_gr') && a.ownedQuantity >= 1,
    );
    final hasBoughtGold = state.hasBoughtGold || ownsGoldNow;

    // 2. Marmara kontrol yüzdesi
    RegionModel? marmara;
    for (final r in regions) {
      if (r.id == 'marmara') {
        marmara = r;
        break;
      }
    }
    final marmaraProgress = marmara?.controlProgress ?? 0.0;
    final marmaraConquered = marmara?.isConquered ?? false;

    // 3. Sahip olunan mülklerdeki en yüksek seviye
    int maxOwnedLevel = 0;
    int regionsWithOwnedProperty = 0;
    for (final r in regions) {
      bool regionHasOwned = false;
      for (final p in r.properties) {
        if (p.isOwned) {
          regionHasOwned = true;
          if (p.level > maxOwnedLevel) maxOwnedLevel = p.level;
        }
      }
      if (regionHasOwned) regionsWithOwnedProperty++;
    }

    // 4. Bağlı kişi sayısı
    final recruitedCount = contacts.where((c) => c.isRecruited).length;

    // 5. Düşük radar (%20 altı) geçirilen hafta sayısı
    final lowRadarWeeks = state.lowRadarWeeks;

    AchievementModel buildItem({
      required String id,
      required String title,
      required String description,
      required double rewardMoney,
      required double rewardNetwork,
      required double rawProgress,
      required bool conditionMet,
      required String rawProgressText,
    }) {
      final isDone = completed.contains(id) || conditionMet;
      if (isDone) completed.add(id);
      final isClaimed = claimed.contains(id);

      return AchievementModel(
        id: id,
        title: title,
        description: description,
        rewardMoney: rewardMoney,
        rewardNetwork: rewardNetwork,
        progress: isDone ? 1.0 : rawProgress.clamp(0.0, 1.0),
        progressText: isDone ? 'Tamamlandı' : rawProgressText,
        isCompleted: isDone,
        isClaimed: isClaimed,
      );
    }

    final loc = LocalizationService.instance;
    final list = <AchievementModel>[
      buildItem(
        id: 'first_gold',
        title: loc.t('ach_first_gold_title'),
        description: loc.t('ach_first_gold_desc'),
        rewardMoney: 250.0,
        rewardNetwork: 0.02,
        rawProgress: hasBoughtGold ? 1.0 : 0.0,
        conditionMet: hasBoughtGold,
        rawProgressText: hasBoughtGold
            ? (loc.isEnglish ? '1/1 Gold' : '1/1 Altın')
            : (loc.isEnglish ? '0/1 Gold' : '0/1 Altın'),
      ),
      buildItem(
        id: 'first_contact',
        title: loc.t('ach_first_contact_title'),
        description: loc.t('ach_first_contact_desc'),
        rewardMoney: 350.0,
        rewardNetwork: 0.02,
        rawProgress: recruitedCount >= 1 ? 1.0 : 0.0,
        conditionMet: recruitedCount >= 1,
        rawProgressText:
            loc.isEnglish ? '$recruitedCount/1 Contact' : '$recruitedCount/1 Kişi',
      ),
      buildItem(
        id: 'marmara_100',
        title: loc.t('ach_marmara_100_title'),
        description: loc.t('ach_marmara_100_desc'),
        rewardMoney: 1500.0,
        rewardNetwork: 0.05,
        rawProgress: marmaraProgress,
        conditionMet: marmaraConquered,
        rawProgressText: '%${(marmaraProgress * 100).round()}',
      ),
      buildItem(
        id: 'first_lv3',
        title: loc.t('ach_first_lv3_title'),
        description: loc.t('ach_first_lv3_desc'),
        rewardMoney: 2500.0,
        rewardNetwork: 0.04,
        rawProgress: maxOwnedLevel / PropertyModel.maxLevel,
        conditionMet: maxOwnedLevel >= PropertyModel.maxLevel,
        rawProgressText: loc.isEnglish
            ? 'Lv.$maxOwnedLevel / Lv.3'
            : 'Sv.$maxOwnedLevel / Sv.3',
      ),
      buildItem(
        id: 'low_radar_5w',
        title: loc.t('ach_low_radar_5w_title'),
        description: loc.t('ach_low_radar_5w_desc'),
        rewardMoney: 1200.0,
        rewardNetwork: 0.04,
        rawProgress: lowRadarWeeks / 5.0,
        conditionMet: lowRadarWeeks >= 5,
        rawProgressText: loc.isEnglish
            ? '${lowRadarWeeks.clamp(0, 5)}/5 Wks'
            : '${lowRadarWeeks.clamp(0, 5)}/5 Hafta',
      ),
      buildItem(
        id: 'three_regions',
        title: loc.t('ach_three_regions_title'),
        description: loc.t('ach_three_regions_desc'),
        rewardMoney: 4000.0,
        rewardNetwork: 0.06,
        rawProgress: regionsWithOwnedProperty / 3.0,
        conditionMet: regionsWithOwnedProperty >= 3,
        rawProgressText: loc.isEnglish
            ? '$regionsWithOwnedProperty/3 Regions'
            : '$regionsWithOwnedProperty/3 Bölge',
      ),
    ];

    final updatedState = state.copyWith(
      completedIds: completed,
      claimedIds: claimed,
      hasBoughtGold: hasBoughtGold,
    );

    return (achievements: list, updatedState: updatedState);
  }
}
