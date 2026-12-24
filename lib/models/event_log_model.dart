/// İstihbarat Arşivi'nde kaydedilen kritik olay kategorileri.
enum EventLogCategory {
  property,
  upgrade,
  silent,
  regionUnlock,
  crisis,
  rival,
  rankUp,
  economy,
  lifestyle,
  story,
}

extension EventLogCategoryExtension on EventLogCategory {
  String get storageKey {
    switch (this) {
      case EventLogCategory.property:
        return 'property';
      case EventLogCategory.upgrade:
        return 'upgrade';
      case EventLogCategory.silent:
        return 'silent';
      case EventLogCategory.regionUnlock:
        return 'region_unlock';
      case EventLogCategory.crisis:
        return 'crisis';
      case EventLogCategory.rival:
        return 'rival';
      case EventLogCategory.rankUp:
        return 'rank_up';
      case EventLogCategory.economy:
        return 'economy';
      case EventLogCategory.lifestyle:
        return 'lifestyle';
      case EventLogCategory.story:
        return 'story';
    }
  }

  String get labelTr {
    switch (this) {
      case EventLogCategory.property:
        return 'MÜLK';
      case EventLogCategory.upgrade:
        return 'YÜKSELTME';
      case EventLogCategory.silent:
        return 'PARAVAN';
      case EventLogCategory.regionUnlock:
        return 'BÖLGE';
      case EventLogCategory.crisis:
        return 'KRİZ';
      case EventLogCategory.rival:
        return 'RAKİP';
      case EventLogCategory.rankUp:
        return 'RÜTBE';
      case EventLogCategory.economy:
        return 'EKONOMİ';
      case EventLogCategory.lifestyle:
        return 'CEMİYET';
      case EventLogCategory.story:
        return 'HİKÂYE';
    }
  }

  static EventLogCategory fromStorageKey(String? key) {
    switch (key) {
      case 'upgrade':
        return EventLogCategory.upgrade;
      case 'silent':
        return EventLogCategory.silent;
      case 'region_unlock':
        return EventLogCategory.regionUnlock;
      case 'crisis':
        return EventLogCategory.crisis;
      case 'rival':
        return EventLogCategory.rival;
      case 'rank_up':
        return EventLogCategory.rankUp;
      case 'economy':
        return EventLogCategory.economy;
      case 'lifestyle':
        return EventLogCategory.lifestyle;
      case 'story':
        return EventLogCategory.story;
      default:
        return EventLogCategory.property;
    }
  }
}

/// İstihbarat Arşivi zaman tünelindeki tek bir olay kaydını temsil eder.
class EventLogModel {
  final String id;
  final int week;
  final EventLogCategory category;
  final String title;
  final String detail;
  final DateTime timestamp;

  const EventLogModel({
    required this.id,
    required this.week,
    required this.category,
    required this.title,
    required this.detail,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'week': week,
        'category': category.storageKey,
        'title': title,
        'detail': detail,
        'timestamp': timestamp.toIso8601String(),
      };

  factory EventLogModel.fromJson(Map<String, dynamic> json) {
    final rawTime = json['timestamp'] as String?;
    return EventLogModel(
      id: (json['id'] as String?) ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      week: (json['week'] as num?)?.toInt() ?? 1,
      category: EventLogCategoryExtension.fromStorageKey(
        json['category'] as String?,
      ),
      title: (json['title'] as String?) ?? 'İstihbarat Kaydı',
      detail: (json['detail'] as String?) ?? '',
      timestamp:
          (rawTime != null ? DateTime.tryParse(rawTime) : null) ?? DateTime.now(),
    );
  }
}
