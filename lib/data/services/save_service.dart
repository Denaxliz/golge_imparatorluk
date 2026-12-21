import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/asset_model.dart';
import '../models/contact_model.dart';
import '../models/player_profile_model.dart';
import '../models/region_model.dart';

class SaveService {
  static const String _saveKey = 'golge_imparatorluk_save_v1';
  static const String _profileKey = 'golge_imparatorluk_profile_v1';

  Future<void> saveGame({
    required int week,
    required int crisisIndex,
    required double balance,
    required double radar,
    required double inflation,
    required double shadowNetwork,
    required double loyalty,
    required List<AssetModel> assets,
    required List<ContactModel> contacts,
    required List<RegionModel> regions,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final ownedProperties = <String>[];
    for (final region in regions) {
      for (final prop in region.properties) {
        if (prop.isOwned) ownedProperties.add(prop.id);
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
      'ownedProperties': ownedProperties,
      'recruitedContacts': contacts
          .where((c) => c.isRecruited)
          .map((c) => c.id)
          .toList(),
      'assets': {
        for (final a in assets)
          a.id: {
            'qty': a.ownedQuantity,
            'price': a.currentPrice,
            'prevPrice': a.previousPrice,
            'pressure': a.playerDemandPressure,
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
}