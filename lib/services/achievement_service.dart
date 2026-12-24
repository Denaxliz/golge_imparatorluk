import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/asset_model.dart';
import '../data/models/contact_model.dart';
import '../data/models/region_model.dart';
import '../models/achievement_model.dart';
import '../models/advisor_model.dart';
import '../models/politics_model.dart';
import '../models/reputation_models.dart';
import 'localization_service.dart';

/// 12 Yeraltı Başarımının ilerleme değerlendirmesini ve SharedPreferences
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

  /// Mevcut oyun verilerine göre 12 Yeraltı Başarımını değerlendirir ve
  /// yeni tamamlananları kalıcı [completedIds] kümesine ekler.
  ({List<AchievementModel> achievements, AchievementProgressState updatedState})
      evaluate({
    required AchievementProgressState state,
    required List<RegionModel> regions,
    required List<AssetModel> assets,
    required List<ContactModel> contacts,
    double balance = 0.0,
    List<AdvisorModel> advisors = const [],
    PhilanthropyStateModel? philanthropy,
    PoliticsStateModel? politicsState,
    int resolvedCrisesCount = 0,
    int counterOpsCount = 0,
    double loyalty = 0.0,
  }) {
    final completed = Set<String>.from(state.completedIds);
    final claimed = Set<String>.from(state.claimedIds);
    final loc = LocalizationService.instance;
    final en = loc.isEnglish;

    // 1. Altın kontrolü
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

    // 3. Mülk sayısı, en yüksek seviye ve bölge sayısı
    int ownedPropertiesCount = 0;
    int maxOwnedLevel = 0;
    int regionsWithOwnedProperty = 0;
    for (final r in regions) {
      bool regionHasOwned = false;
      for (final p in r.properties) {
        if (p.isOwned) {
          ownedPropertiesCount++;
          regionHasOwned = true;
          if (p.level > maxOwnedLevel) maxOwnedLevel = p.level;
        }
      }
      if (regionHasOwned) regionsWithOwnedProperty++;
    }

    // 4. Bağlı kişi sayısı
    final recruitedCount = contacts.where((c) => c.isRecruited).length;

    // 5. Düşük radar (%20 altı) hafta sayısı
    final lowRadarWeeks = state.lowRadarWeeks;

    // 6. Kurmay sayısı (4 kurmayın tamamı)
    final hiredAdvisorsCount = advisors.where((a) => a.isHired).length;

    // 7. Halkın Babası: Vakıf/Hayırseverlik 100 veya (%100 sadakat + vakıf/eser)
    final philScore = philanthropy?.philanthropyScore ?? 0;
    final hasCivicAction = (philanthropy?.hasFoundation ?? false) ||
        (philanthropy?.builtPublicWorks.isNotEmpty ?? false) ||
        (philanthropy?.activeScholarshipCount ?? 0) > 0;
    final peoplesFatherMet =
        philScore >= 100 || (loyalty >= 0.995 && hasCivicAction);
    final peoplesFatherProgress = peoplesFatherMet
        ? 1.0
        : (philScore / 100.0).clamp(0.0, 1.0);

    // 8. Siyasi Güç: Seçimi kazanmış olmak
    final wonElection = politicsState?.didWinActiveTerm ?? false;

    // 9. Kuzgun Avcısı: 3 kriz atlat veya karşı op tamamla
    final kuzgunProgressCount = resolvedCrisesCount + counterOpsCount;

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
        progressText: isDone
            ? (en ? 'Completed' : 'Tamamlandı')
            : rawProgressText,
        isCompleted: isDone,
        isClaimed: isClaimed,
      );
    }

    final list = <AchievementModel>[
      // 1-6: Klasik Yeraltı Görevleri (eski kayıtlarla %100 uyumlu ID'ler)
      buildItem(
        id: 'first_gold',
        title: loc.t('ach_first_gold_title'),
        description: loc.t('ach_first_gold_desc'),
        rewardMoney: 250.0,
        rewardNetwork: 0.02,
        rawProgress: hasBoughtGold ? 1.0 : 0.0,
        conditionMet: hasBoughtGold,
        rawProgressText: hasBoughtGold
            ? (en ? '1/1 Gold' : '1/1 Altın')
            : (en ? '0/1 Gold' : '0/1 Altın'),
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
            en ? '$recruitedCount/1 Contact' : '$recruitedCount/1 Kişi',
      ),
      buildItem(
        id: 'empire_builder',
        title: en ? 'Empire Builder' : 'İmparatorluk Kurucusu',
        description: en
            ? 'Own at least 3 properties across the map.'
            : 'Harita üzerinde en az 3 mülk sahibi ol.',
        rewardMoney: 1000.0,
        rewardNetwork: 0.03,
        rawProgress: ownedPropertiesCount / 3.0,
        conditionMet: ownedPropertiesCount >= 3,
        rawProgressText: en
            ? '${ownedPropertiesCount.clamp(0, 3)}/3 Props'
            : '${ownedPropertiesCount.clamp(0, 3)}/3 Mülk',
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
        rawProgressText: en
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
        rawProgressText: en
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
        rawProgressText: en
            ? '$regionsWithOwnedProperty/3 Regions'
            : '$regionsWithOwnedProperty/3 Bölge',
      ),
      // 7-12: Yeni Yeraltı Başarımları
      buildItem(
        id: 'first_million',
        title: en ? 'First Million' : 'İlk Milyon',
        description: en
            ? 'Accumulate 1,000,000 TL in clean cash balance.'
            : 'Temiz kasa bakiyende 1.000.000 TL nakit biriktir.',
        rewardMoney: 25000.0,
        rewardNetwork: 0.06,
        rawProgress: (balance / 1000000.0).clamp(0.0, 1.0),
        conditionMet: balance >= 1000000.0,
        rawProgressText: '%${((balance / 1000000.0) * 100).clamp(0, 100).round()}',
      ),
      buildItem(
        id: 'shadow_council',
        title: en ? 'Shadow Council' : 'Gölge Meclisi',
        description: en
            ? 'Hire all 4 core Shadow Advisors to your inner circle.'
            : '4 çekirdek Gölge Kurmayının tamamını kadrona bağla.',
        rewardMoney: 6000.0,
        rewardNetwork: 0.05,
        rawProgress: hiredAdvisorsCount / 4.0,
        conditionMet: hiredAdvisorsCount >= 4,
        rawProgressText: en
            ? '$hiredAdvisorsCount/4 Advisors'
            : '$hiredAdvisorsCount/4 Kurmay',
      ),
      buildItem(
        id: 'peoples_father',
        title: en ? 'Father of the People' : 'Halkın Babası',
        description: en
            ? 'Reach 100 Philanthropy score or 100% loyalty with active foundation work.'
            : 'Hayırseverlik puanını 100 yap veya vakıf faaliyetiyle %100 sadakate ulaş.',
        rewardMoney: 8000.0,
        rewardNetwork: 0.05,
        rawProgress: peoplesFatherProgress,
        conditionMet: peoplesFatherMet,
        rawProgressText: '$philScore/100',
      ),
      buildItem(
        id: 'political_power',
        title: en ? 'Political Power' : 'Siyasi Güç',
        description: en
            ? 'Win a municipal / political election via the Politics Table.'
            : 'Siyaset Masası üzerinden desteklediğin adayla seçimi kazan.',
        rewardMoney: 10000.0,
        rewardNetwork: 0.06,
        rawProgress: wonElection ? 1.0 : 0.0,
        conditionMet: wonElection,
        rawProgressText: wonElection
            ? (en ? '1/1 Election' : '1/1 Seçim')
            : (en ? '0/1 Election' : '0/1 Seçim'),
      ),
      buildItem(
        id: 'kuzgun_hunter',
        title: en ? 'Kuzgun Hunter' : 'Kuzgun Avcısı',
        description: en
            ? 'Resolve 3 crises or execute counter-operations against Kuzgun Family.'
            : 'En az 3 kriz dosyasını kapat veya Kuzgun Ailesi\'ne karşı operasyon yap.',
        rewardMoney: 5000.0,
        rewardNetwork: 0.04,
        rawProgress: kuzgunProgressCount / 3.0,
        conditionMet: kuzgunProgressCount >= 3,
        rawProgressText: en
            ? '${kuzgunProgressCount.clamp(0, 3)}/3 Ops'
            : '${kuzgunProgressCount.clamp(0, 3)}/3 Kriz/Op',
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
