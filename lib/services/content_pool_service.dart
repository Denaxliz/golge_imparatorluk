import 'dart:math';

/// Gazete manşetleri, şifreli telefon mesajları ve kurmay ikilemleri için
/// tekrar önleyici Shuffle Bag + Cooldown havuz yöneticisi.
///
/// Bir içerik ID'si gösterildikten sonra en az [cooldownWeeks] hafta boyunca
/// (veya havuzdaki diğer tüm içerikler görülmeden) tekrar seçilmez.
class ContentPoolService {
  static const int defaultCooldownWeeks = 10;

  /// İçerik ID -> en son gösterildiği hafta numarası.
  final Map<String, int> _lastUsedWeekById = <String, int>{};

  /// Son kullanılan içerik ID'lerinin hafif listesi (kronolojik).
  List<String> get recentEventIds => _lastUsedWeekById.keys.toList();

  /// Havuzdan cooldown şartına uyan taze bir öğe seçer.
  /// Tüm öğeler son [cooldownWeeks] hafta içinde görüldüyse en eski görülenler
  /// arasından rastgele seçim yapar (gerçek shuffle-bag davranışı).
  T? pickFresh<T>({
    required List<T> pool,
    required String Function(T item) idOf,
    required int currentWeek,
    required Random random,
    int cooldownWeeks = defaultCooldownWeeks,
    Set<String> extraExcludedIds = const {},
  }) {
    if (pool.isEmpty) return null;

    final allowed = pool
        .where((item) => !extraExcludedIds.contains(idOf(item)))
        .toList();
    final source = allowed.isNotEmpty ? allowed : pool;

    // 1. Öncelik: Hiç görülmemiş veya cooldown süresini doldurmuş öğeler
    final fresh = <T>[];
    for (final item in source) {
      final id = idOf(item);
      final lastWeek = _lastUsedWeekById[id];
      if (lastWeek == null || (currentWeek - lastWeek) >= cooldownWeeks) {
        fresh.add(item);
      }
    }

    if (fresh.isNotEmpty) {
      final picked = fresh[random.nextInt(fresh.length)];
      markUsed(idOf(picked), currentWeek);
      return picked;
    }

    // 2. Havuz tükendiyse: en uzun süre önce gösterilen öğeler arasından seç
    int oldestWeek = 1 << 30;
    for (final item in source) {
      final w = _lastUsedWeekById[idOf(item)] ?? -9999;
      if (w < oldestWeek) oldestWeek = w;
    }
    final oldestGroup = source
        .where((item) => (_lastUsedWeekById[idOf(item)] ?? -9999) <= oldestWeek)
        .toList();
    final picked = oldestGroup[random.nextInt(oldestGroup.length)];
    markUsed(idOf(picked), currentWeek);
    return picked;
  }

  void markUsed(String id, int week) {
    _lastUsedWeekById[id] = week;
    // Kayıt boyutunu hafif tutmak için en eski fazlalıkları 120 kayıtta sınırla
    if (_lastUsedWeekById.length > 120) {
      final sortedEntries = _lastUsedWeekById.entries.toList()
        ..sort((a, b) => a.value.compareTo(b.value));
      final removeCount = _lastUsedWeekById.length - 120;
      for (int i = 0; i < removeCount; i++) {
        _lastUsedWeekById.remove(sortedEntries[i].key);
      }
    }
  }

  void clear() {
    _lastUsedWeekById.clear();
  }

  Map<String, dynamic> toJson() => Map<String, dynamic>.from(_lastUsedWeekById);

  void loadFromJson(dynamic raw) {
    _lastUsedWeekById.clear();
    if (raw is Map<String, dynamic>) {
      for (final entry in raw.entries) {
        final w = (entry.value as num?)?.toInt();
        if (w != null) {
          _lastUsedWeekById[entry.key] = w;
        }
      }
    }
  }
}
