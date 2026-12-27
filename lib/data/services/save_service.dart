import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/asset_model.dart';
import '../models/contact_model.dart';
import '../models/crisis_card_model.dart';
import '../models/player_profile_model.dart';
import '../models/profile_photo_slot_model.dart';
import '../models/region_model.dart';
import '../../models/advisor_model.dart';
import '../../models/bank_models.dart';
import '../../models/difficulty_model.dart';
import '../../models/event_chain_model.dart';
import '../../models/game_mode_model.dart';
import '../../models/loan_model.dart';
import '../../models/luxury_asset_model.dart';
import '../../models/market_asset_model.dart';
import '../../models/message_model.dart';
import '../../models/police_model.dart';
import '../../models/politics_model.dart';
import '../../models/relationship_model.dart';
import '../../models/reputation_models.dart';
import '../../models/scenario_model.dart';
import '../../models/security_model.dart';
import '../../models/story_chapter_model.dart';

class SaveService {
  static const String _saveKey = 'golge_imparatorluk_save_v1';
  static const String _profileKey = 'golge_imparatorluk_profile_v1';
  static const String _photoSlotsKey = 'golge_imparatorluk_photo_slots_v1';
  static const String _modeUnlocksKey = 'golge_imparatorluk_mode_unlocks_v1';
  static const String _hasSeenIntroKey = 'hasSeenIntro';
  static const String _selectedOriginKey = 'selectedPlayerOrigin';

  Future<void> saveGame({
    required int week,
    required int crisisIndex,
    required double balance,
    required double dirtyCash,
    required double radar,
    required double inflation,
    required double shadowNetwork,
    required double loyalty,
    required GameMode gameMode,
    GameDifficulty difficulty = GameDifficulty.standard,
    required int resolvedCrisesCount,
    required int highestRankTier,
    required double peakWeeklyIncome,
    required int rivalHostileMovesCount,
    required int lastCounterOpWeek,
    required int lastAdApWeek,
    required int rivalSuppressedUntilWeek,
    required int rivalTruceUntilWeek,
    required int intelFiles,
    required ActiveLoanModel? activeLoan,
    required List<ResolvedCrisisRecord> resolvedCrises,
    required List<LuxuryAssetModel> luxuryAssets,
    required List<RelationshipModel> relationships,
    required int totalPrestige,
    required String? latestTabloidHeadline,
    required int bonusPrestige,
    required int lastPartyWeek,
    required String? lastPartyTitle,
    required String? lastPartyDetail,
    required String? activeLifestyleCrisisId,
    required Set<String> seenLifestyleCrisisIds,
    required List<CompletedStoryRecord> completedStoryRecords,
    required List<SecurityUnitModel> securityUnits,
    required List<ShadowMessageModel> shadowMessages,
    required Set<String> ownedAuctionItemIds,
    required int lastCompletedAuctionWeek,
    required PoliticsStateModel politicsState,
    required String? manipulatedAssetId,
    required int manipulatedAssetRecoverWeek,
    required int lastManipulationWeek,
    required ActiveEventChainState? activeEventChain,
    required Set<String> completedEventChainIds,
    required List<AdvisorModel> advisors,
    required bool isInPrison,
    required int prisonWeeksLeft,
    required int prisonActionUsedWeek,
    required Set<String> wonTenderIds,
    required StartingScenario startingScenario,
    required bool hasSeenOnboarding,
    List<EconomySnapshot> economyHistory = const [],
    PhilanthropyStateModel? philanthropyState,
    PoliceRelationModel? policeRelation,
    BankStateModel? bankState,
    int darkChoicesCount = 0,
    int cleanChoicesCount = 0,
    String? playerOriginKey,
    List<String> ownedLifestyleItemIds = const [],
    List<String> unlockedPhoneContactIds = const [],
    Map<String, int> cyprusFacilityLevels = const {},
    Map<String, dynamic>? recentEventHistory,
    required List<AssetModel> assets,
    required List<ContactModel> contacts,
    required List<RegionModel> regions,
    String? slotKey,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final ownedProperties = <String>[];
    final propertyLevels = <String, int>{};
    final silentProperties = <String>[];
    for (final region in regions) {
      for (final prop in region.properties) {
        if (prop.isOwned) {
          ownedProperties.add(prop.id);
          propertyLevels[prop.id] = prop.level.clamp(1, PropertyModel.maxLevel);
          if (prop.isSilent) {
            silentProperties.add(prop.id);
          }
        }
      }
    }

    final data = {
      'week': week,
      'crisisIndex': crisisIndex,
      'balance': balance,
      'dirtyCash': dirtyCash,
      'radar': radar,
      'inflation': inflation,
      'shadowNetwork': shadowNetwork,
      'loyalty': loyalty,
      'gameMode': gameMode.storageKey,
      'difficulty': difficulty.storageKey,
      'resolvedCrisesCount': resolvedCrisesCount,
      'highestRankTier': highestRankTier,
      'peakWeeklyIncome': peakWeeklyIncome,
      'rivalHostileMovesCount': rivalHostileMovesCount,
      'lastCounterOpWeek': lastCounterOpWeek,
      'lastAdApWeek': lastAdApWeek,
      'rivalSuppressedUntilWeek': rivalSuppressedUntilWeek,
      'rivalTruceUntilWeek': rivalTruceUntilWeek,
      'intelFiles': intelFiles,
      'activeLoan': activeLoan?.toJson(),
      'resolvedCrises':
          resolvedCrises.take(5).map((r) => r.toJson()).toList(),
      'ownedLuxuryAssetIds': luxuryAssets
          .where((item) => item.isOwned)
          .map((item) => item.id)
          .toList(),
      'luxuryAssets': {
        for (final item in luxuryAssets)
          if (item.ownedCount > 0) item.id: item.ownedCount,
      },
      'relationshipLevels': {
        for (final rel in relationships) rel.id: rel.relationshipLevel,
      },
      'relationshipStatus': {
        for (final rel in relationships) rel.id: rel.isDating,
      },
      'relationships': {
        for (final rel in relationships) rel.id: rel.toStateJson(),
      },
      'totalPrestige': totalPrestige,
      'latestTabloidHeadline': latestTabloidHeadline,
      'bonusPrestige': bonusPrestige,
      'lastPartyWeek': lastPartyWeek,
      'lastPartyTitle': lastPartyTitle,
      'lastPartyDetail': lastPartyDetail,
      'activeLifestyleCrisisId': activeLifestyleCrisisId,
      'seenLifestyleCrisisIds': seenLifestyleCrisisIds.toList(),
      'completedStoryRecords':
          completedStoryRecords.map((r) => r.toJson()).toList(),
      'hiredSecurityIds': securityUnits
          .where((u) => u.isHired)
          .map((u) => u.id)
          .toList(),
      'shadowMessages':
          shadowMessages.take(20).map((m) => m.toJson()).toList(),
      'ownedAuctionItemIds': ownedAuctionItemIds.toList(),
      'lastCompletedAuctionWeek': lastCompletedAuctionWeek,
      'politicsState': politicsState.toJson(),
      'manipulatedAssetId': manipulatedAssetId,
      'manipulatedAssetRecoverWeek': manipulatedAssetRecoverWeek,
      'lastManipulationWeek': lastManipulationWeek,
      'activeEventChain': activeEventChain?.toJson(),
      'completedEventChainIds': completedEventChainIds.toList(),
      'advisors': {
        for (final adv in advisors) adv.id: adv.toStateJson(),
      },
      'isInPrison': isInPrison,
      'prisonWeeksLeft': prisonWeeksLeft,
      'prisonActionUsedWeek': prisonActionUsedWeek,
      'wonTenderIds': wonTenderIds.toList(),
      'startingScenario': startingScenario.storageKey,
      'hasSeenOnboarding': hasSeenOnboarding,
      'economyHistory': economyHistory
          .take(EconomySnapshot.maxSnapshots)
          .map((e) => e.toJson())
          .toList(),
      'philanthropyState': (philanthropyState ?? PhilanthropyStateModel()).toJson(),
      'philanthropyScore': philanthropyState?.philanthropyScore ?? 0,
      'hasFoundation': philanthropyState?.hasFoundation ?? false,
      'activeScholarshipCount': philanthropyState?.activeScholarshipCount ?? 0,
      'builtPublicWorks': philanthropyState?.builtPublicWorks ?? const <String>[],
      'policeRelation': (policeRelation ?? PoliceRelationModel()).toJson(),
      'bankState': (bankState ?? BankStateModel()).toJson(),
      'creditScore': bankState?.creditScore ?? BankStateModel.defaultCreditScore,
      'darkChoicesCount': darkChoicesCount,
      'cleanChoicesCount': cleanChoicesCount,
      'playerOrigin': ?playerOriginKey,
      'ownedLifestyleItemIds': ownedLifestyleItemIds,
      'unlockedPhoneContactIds': unlockedPhoneContactIds,
      'cyprusFacilityLevels': cyprusFacilityLevels,
      'recentEventIds': ?recentEventHistory,
      'ownedProperties': ownedProperties,
      'propertyLevels': propertyLevels,
      'silentProperties': silentProperties,
      'regionMunicipalityRelations': {
        for (final r in regions)
          r.id: r.municipalityRelation.clamp(0.0, 1.0),
      },
      'recruitedContacts': contacts
          .where((c) => c.isRecruited)
          .map((c) => c.id)
          .toList(),
      'contactLoyalties': {
        for (final c in contacts)
          if (c.isRecruited) c.id: c.loyalty.clamp(0.0, 100.0),
      },
      'contactActionWeeks': {
        for (final c in contacts)
          if (c.isRecruited && c.lastActionWeek > 0) c.id: c.lastActionWeek,
      },
      'assets': {
        for (final a in assets)
          a.id: {
            'qty': a.ownedQuantity,
            'price': a.currentPrice,
            'prevPrice': a.previousPrice,
            'pressure': a.playerDemandPressure,
            'avgCost': a.averageCost,
            'history': a.priceHistory,
          },
      },
    };

    await prefs.setString(slotKey ?? _saveKey, jsonEncode(data));
  }

  Future<Map<String, dynamic>?> loadGame({String? slotKey}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(slotKey ?? _saveKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSave({String? slotKey}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(slotKey ?? _saveKey);
  }

  Future<void> saveProfile(PlayerProfileModel profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  /// İlk açılış hikâye/köken ekranının görülüp görülmediğini kaydeder.
  Future<void> saveHasSeenIntro(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hasSeenIntroKey, value);
  }

  /// İlk açılış hikâye/köken ekranının daha önce görülüp görülmediğini döner.
  Future<bool> loadHasSeenIntro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hasSeenIntroKey) ?? false;
  }

  /// Seçilen başlangıç kökeni anahtarını kaydeder.
  Future<void> saveSelectedOriginKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedOriginKey, key);
  }

  /// Kayıtlı başlangıç kökeni anahtarını döner.
  Future<String?> loadSelectedOriginKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedOriginKey);
  }

  /// Oyun modlarının kalıcı açılım istatistiklerini (zaferler, zor mod rekoru, başarım) kaydeder.
  Future<void> saveModeUnlockProgress(ModeUnlockProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeUnlocksKey, jsonEncode(progress.toJson()));
  }

  /// Kalıcı mod açılım istatistiklerini yükler (eski kayıtlarda güvenle sıfır döner).
  Future<ModeUnlockProgress> loadModeUnlockProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_modeUnlocksKey);
    if (raw == null || raw.isEmpty) return const ModeUnlockProgress();
    try {
      return ModeUnlockProgress.fromJson(jsonDecode(raw));
    } catch (_) {
      return const ModeUnlockProgress();
    }
  }

  Future<PlayerProfileModel?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return PlayerProfileModel.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  /// 3 profil fotoğrafı slotunu ve 24 saatlik kilit sürelerini kaydeder.
  Future<void> savePhotoSlots(List<ProfilePhotoSlotModel> slots) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(slots.map((s) => s.toJson()).toList());
    await prefs.setString(_photoSlotsKey, encoded);
  }

  /// Kayıtlı profil fotoğrafı slotlarını yükler; eksik varsa 3 slota tamamlar.
  Future<List<ProfilePhotoSlotModel>> loadPhotoSlots() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_photoSlotsKey);
    if (raw == null || raw.isEmpty) {
      return ProfilePhotoSlotModel.createEmptySlots();
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final now = DateTime.now();
      final result = ProfilePhotoSlotModel.createEmptySlots();

      for (int i = 0; i < decoded.length && i < ProfilePhotoSlotModel.totalSlots; i++) {
        final item = decoded[i];
        if (item is Map<String, dynamic>) {
          final parsed = ProfilePhotoSlotModel.fromJson(item, i).clearExpiredLock(now: now);
          final targetIndex = parsed.slotIndex.clamp(0, ProfilePhotoSlotModel.totalSlots - 1);
          result[targetIndex] = parsed;
        }
      }
      return result;
    } catch (_) {
      return ProfilePhotoSlotModel.createEmptySlots();
    }
  }
}