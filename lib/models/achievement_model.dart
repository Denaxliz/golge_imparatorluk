/// Oyuncunun takip edip ödül alabileceği tek bir görev / başarım modeli.
class AchievementModel {
  final String id;
  final String title;
  final String description;
  final double rewardMoney;
  final double rewardNetwork;
  final double progress; // 0.0 - 1.0
  final String progressText;
  final bool isCompleted;
  final bool isClaimed;

  const AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardMoney,
    required this.rewardNetwork,
    required this.progress,
    required this.progressText,
    required this.isCompleted,
    required this.isClaimed,
  });

  /// Görev tamamlandıysa ve ödülü henüz alınmadıysa true döner.
  bool get canClaim => isCompleted && !isClaimed;

  AchievementModel copyWith({
    double? progress,
    String? progressText,
    bool? isCompleted,
    bool? isClaimed,
  }) {
    return AchievementModel(
      id: id,
      title: title,
      description: description,
      rewardMoney: rewardMoney,
      rewardNetwork: rewardNetwork,
      progress: progress ?? this.progress,
      progressText: progressText ?? this.progressText,
      isCompleted: isCompleted ?? this.isCompleted,
      isClaimed: isClaimed ?? this.isClaimed,
    );
  }
}

/// Görev ilerlemelerinin SharedPreferences içinde saklanan kalıcı durumu.
class AchievementProgressState {
  final Set<String> completedIds;
  final Set<String> claimedIds;
  final int lowRadarWeeks;
  final bool hasBoughtGold;

  const AchievementProgressState({
    this.completedIds = const {},
    this.claimedIds = const {},
    this.lowRadarWeeks = 0,
    this.hasBoughtGold = false,
  });

  AchievementProgressState copyWith({
    Set<String>? completedIds,
    Set<String>? claimedIds,
    int? lowRadarWeeks,
    bool? hasBoughtGold,
  }) {
    return AchievementProgressState(
      completedIds: completedIds ?? this.completedIds,
      claimedIds: claimedIds ?? this.claimedIds,
      lowRadarWeeks: lowRadarWeeks ?? this.lowRadarWeeks,
      hasBoughtGold: hasBoughtGold ?? this.hasBoughtGold,
    );
  }

  Map<String, dynamic> toJson() => {
        'completedIds': completedIds.toList(),
        'claimedIds': claimedIds.toList(),
        'lowRadarWeeks': lowRadarWeeks,
        'hasBoughtGold': hasBoughtGold,
      };

  factory AchievementProgressState.fromJson(Map<String, dynamic> json) {
    final completedRaw = json['completedIds'];
    final claimedRaw = json['claimedIds'];

    return AchievementProgressState(
      completedIds: completedRaw is List
          ? completedRaw.map((e) => e.toString()).toSet()
          : const {},
      claimedIds: claimedRaw is List
          ? claimedRaw.map((e) => e.toString()).toSet()
          : const {},
      lowRadarWeeks: (json['lowRadarWeeks'] as num?)?.toInt() ?? 0,
      hasBoughtGold: (json['hasBoughtGold'] as bool?) ?? false,
    );
  }
}
