import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Rütbe atlandığında seçilebilen kalıcı yetenekler (perk).
enum PlayerPerk {
  bureaucracyFriend,
  darkMerchant,
  ironDiscipline,
  logisticsGenius,
}

/// Bir yeteneğin kullanıcı arayüzü ve etki bilgilerini taşır.
class PerkInfo {
  final PlayerPerk perk;
  final String storageKey;
  final String title;
  final String shortEffect;
  final String description;
  final IconData icon;
  final Color color;

  const PerkInfo({
    required this.perk,
    required this.storageKey,
    required this.title,
    required this.shortEffect,
    required this.description,
    required this.icon,
    required this.color,
  });
}

/// Rütbe yetenek (perk) tanımlarını, oyun içi çarpanlarını ve
/// SharedPreferences kalıcı kaydını yöneten servis.
class PerkService {
  static const String _storageKey = 'golge_imparatorluk_perks_v1';

  static const List<PerkInfo> allPerks = [
    PerkInfo(
      perk: PlayerPerk.bureaucracyFriend,
      storageKey: 'bureaucracy_friend',
      title: 'Bürokrasi Dostu',
      shortEffect: 'Haftalık Radar -%2',
      description:
          'İçerideki bağlantılar her hafta sonu Devlet Radarını ekstra %2 düşürür.',
      icon: Icons.account_balance_rounded,
      color: Color(0xFF38BDF8),
    ),
    PerkInfo(
      perk: PlayerPerk.darkMerchant,
      storageKey: 'dark_merchant',
      title: 'Karanlık Tüccar',
      shortEffect: 'Piyasa Satış +%5',
      description:
          'Piyasa ekranındaki tüm emtia satışlarında +%5 ekstra kâr elde edersin.',
      icon: Icons.candlestick_chart_rounded,
      color: Color(0xFF4ADE80),
    ),
    PerkInfo(
      perk: PlayerPerk.ironDiscipline,
      storageKey: 'iron_discipline',
      title: 'Demir Disiplin',
      shortEffect: 'Sadakat Kaybı -%50',
      description:
          'Ağdaki bağlı kişilerin haftalık sadakat düşüşü kalıcı olarak yarıya iner.',
      icon: Icons.shield_rounded,
      color: Color(0xFFC084FC),
    ),
    PerkInfo(
      perk: PlayerPerk.logisticsGenius,
      storageKey: 'logistics_genius',
      title: 'Lojistik Dehası',
      shortEffect: 'Yükseltme -%10',
      description:
          'Tüm bölgelerdeki mülk yükseltme (Sv.2 ve Sv.3) maliyetleri %10 azalır.',
      icon: Icons.engineering_rounded,
      color: Color(0xFFD4AF37),
    ),
  ];

  const PerkService();

  static PerkInfo infoFor(PlayerPerk perk) {
    return allPerks.firstWhere((item) => item.perk == perk);
  }

  static PlayerPerk? _fromKey(String key) {
    for (final item in allPerks) {
      if (item.storageKey == key) return item.perk;
    }
    return null;
  }

  Future<Set<PlayerPerk>> loadPerks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return <PlayerPerk>{};

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final result = <PlayerPerk>{};
      for (final item in decoded) {
        final parsed = _fromKey(item.toString());
        if (parsed != null) result.add(parsed);
      }
      return result;
    } catch (_) {
      return <PlayerPerk>{};
    }
  }

  Future<void> savePerks(Set<PlayerPerk> perks) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      perks.map((p) => infoFor(p).storageKey).toList(),
    );
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> clearPerks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  /// Rütbe atlandığında oyuncuya sunulacak en fazla 2 henüz seçilmemiş yetenek döner.
  List<PerkInfo> nextChoices(Set<PlayerPerk> ownedPerks) {
    final available =
        allPerks.where((p) => !ownedPerks.contains(p.perk)).toList();
    if (available.length <= 2) return available;
    return available.take(2).toList();
  }

  /// Bürokrasi Dostu: Her hafta ekstra -%2 Radar.
  double extraWeeklyRadarReduction(Set<PlayerPerk> perks) =>
      perks.contains(PlayerPerk.bureaucracyFriend) ? 0.02 : 0.0;

  /// Karanlık Tüccar: Piyasa satışlarında +%5 gelir çarpanı.
  double marketSellMultiplier(Set<PlayerPerk> perks) =>
      perks.contains(PlayerPerk.darkMerchant) ? 1.05 : 1.0;

  /// Demir Disiplin: Ağ sadakat düşüşü yarıya iner.
  double contactLoyaltyDecayMultiplier(Set<PlayerPerk> perks) =>
      perks.contains(PlayerPerk.ironDiscipline) ? 0.50 : 1.0;

  /// Lojistik Dehası: Mülk yükseltme maliyetleri -%10.
  double propertyUpgradeCostMultiplier(Set<PlayerPerk> perks) =>
      perks.contains(PlayerPerk.logisticsGenius) ? 0.90 : 1.0;
}
