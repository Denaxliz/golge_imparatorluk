/// 3 haftalık mini görev / olay zincirindeki tek bir karar seçeneği.
class EventChainChoice {
  final String id; // 'A' veya 'B'
  final String label;
  final String stampText;
  final String outcomeText;
  final String tickerHeadline;
  final bool endsChainImmediately;
  final double cleanCashDelta;
  final double dirtyCashDelta;
  final double radarDelta;
  final double networkDelta;
  final int prestigeDelta;
  final int intelFilesDelta;

  const EventChainChoice({
    required this.id,
    required this.label,
    required this.stampText,
    required this.outcomeText,
    required this.tickerHeadline,
    this.endsChainImmediately = false,
    this.cleanCashDelta = 0.0,
    this.dirtyCashDelta = 0.0,
    this.radarDelta = 0.0,
    this.networkDelta = 0.0,
    this.prestigeDelta = 0,
    this.intelFilesDelta = 0,
  });
}

/// Bir olay zincirinin tek bir haftalık aşaması (Aşama 1, 2 veya 3).
class EventChainStage {
  final int stageNumber; // 1..3
  final String stageTitle;
  final String description;
  final EventChainChoice choiceA;
  final EventChainChoice choiceB;

  const EventChainStage({
    required this.stageNumber,
    required this.stageTitle,
    required this.description,
    required this.choiceA,
    required this.choiceB,
  });
}

/// 3 haftaya yayılan tam bir olay zinciri tanımı.
class EventChainModel {
  final String id;
  final String title;
  final String badgeLabel;
  final String coverImagePath;
  final int minStartWeek;
  final List<EventChainStage> stages;

  const EventChainModel({
    required this.id,
    required this.title,
    required this.badgeLabel,
    required this.coverImagePath,
    required this.minStartWeek,
    required this.stages,
  });

  EventChainStage stageByNumber(int number) {
    final idx = (number - 1).clamp(0, stages.length - 1);
    return stages[idx];
  }
}

/// Oyuncunun devam eden 3 haftalık olay zinciri kayıt durumu (SharedPreferences uyumlu).
class ActiveEventChainState {
  final String chainId;
  final int currentStage; // 1, 2 veya 3
  final int dueWeek; // Bu aşamanın aktif olduğu hafta
  final bool stageReady;

  const ActiveEventChainState({
    required this.chainId,
    required this.currentStage,
    required this.dueWeek,
    this.stageReady = true,
  });

  Map<String, dynamic> toJson() => {
        'chainId': chainId,
        'currentStage': currentStage,
        'dueWeek': dueWeek,
        'stageReady': stageReady,
      };

  factory ActiveEventChainState.fromJson(Map<String, dynamic> json) {
    return ActiveEventChainState(
      chainId: (json['chainId'] as String?) ?? '',
      currentStage: (json['currentStage'] as num?)?.toInt() ?? 1,
      dueWeek: (json['dueWeek'] as num?)?.toInt() ?? 1,
      stageReady: (json['stageReady'] as bool?) ?? true,
    );
  }
}
