import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/asset_model.dart';
import '../models/contact_model.dart';
import '../models/crisis_card_model.dart';
import '../models/player_profile_model.dart';
import '../models/profile_photo_slot_model.dart';
import '../models/region_model.dart';
import '../../models/game_mode_model.dart';
import '../../models/loan_model.dart';

class SaveService {
  static const String _saveKey = 'golge_imparatorluk_save_v1';
  static const String _profileKey = 'golge_imparatorluk_profile_v1';
  static const String _photoSlotsKey = 'golge_imparatorluk_photo_slots_v1';

  Future<void> saveGame({
    required int week,
    required int crisisIndex,
    required double balance,
    required double radar,
    required double inflation,
    required double shadowNetwork,
    required double loyalty,
    required GameMode gameMode,
    required int resolvedCrisesCount,
    required int highestRankTier,
    required double peakWeeklyIncome,
    required int rivalHostileMovesCount,
    required int lastCounterOpWeek,
    required int rivalSuppressedUntilWeek,
    required int rivalTruceUntilWeek,
    required int intelFiles,
    required ActiveLoanModel? activeLoan,
    required List<ResolvedCrisisRecord> resolvedCrises,
    required List<AssetModel> assets,
    required List<ContactModel> contacts,
    required List<RegionModel> regions,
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
      'radar': radar,
      'inflation': inflation,
      'shadowNetwork': shadowNetwork,
      'loyalty': loyalty,
      'gameMode': gameMode.storageKey,
      'resolvedCrisesCount': resolvedCrisesCount,
      'highestRankTier': highestRankTier,
      'peakWeeklyIncome': peakWeeklyIncome,
      'rivalHostileMovesCount': rivalHostileMovesCount,
      'lastCounterOpWeek': lastCounterOpWeek,
      'rivalSuppressedUntilWeek': rivalSuppressedUntilWeek,
      'rivalTruceUntilWeek': rivalTruceUntilWeek,
      'intelFiles': intelFiles,
      'activeLoan': activeLoan?.toJson(),
      'resolvedCrises':
          resolvedCrises.take(5).map((r) => r.toJson()).toList(),
      'ownedProperties': ownedProperties,
      'propertyLevels': propertyLevels,
      'silentProperties': silentProperties,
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

    await prefs.setString(_saveKey, jsonEncode(data));
  }

  Future<Map<String, dynamic>?> loadGame() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_saveKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSave() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_saveKey);
  }

  Future<void> saveProfile(PlayerProfileModel profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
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