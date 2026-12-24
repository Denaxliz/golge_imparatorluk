import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_log_model.dart';

/// Oyundaki en önemli son 15 olayı hafta numarasıyla birlikte
/// SharedPreferences içinde saklayan İstihbarat Arşivi servisi.
class EventLogService {
  static const int maxEntries = 15;
  static const String _storageKey = 'golge_imparatorluk_event_log_v1';

  Future<List<EventLogModel>> loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final items = <EventLogModel>[];
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          items.add(EventLogModel.fromJson(entry));
        }
      }
      return items.take(maxEntries).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveLogs(List<EventLogModel> logs) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = logs.take(maxEntries).map((e) => e.toJson()).toList();
    await prefs.setString(_storageKey, jsonEncode(trimmed));
  }

  Future<void> clearLogs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  /// Yeni olayı zaman tünelinin en başına ekler ve toplamda son 15 olayı korur.
  List<EventLogModel> prependEvent(
    List<EventLogModel> current, {
    required int week,
    required EventLogCategory category,
    required String title,
    required String detail,
    String? titleKey,
    Map<String, String>? titleParams,
    String? detailKey,
    Map<String, String>? detailParams,
  }) {
    final now = DateTime.now();
    final newEntry = EventLogModel(
      id: '${now.microsecondsSinceEpoch}_${current.length}',
      week: week,
      category: category,
      title: title,
      detail: detail,
      titleKey: titleKey,
      titleParams: titleParams,
      detailKey: detailKey,
      detailParams: detailParams,
      timestamp: now,
    );
    return [newEntry, ...current].take(maxEntries).toList();
  }
}
