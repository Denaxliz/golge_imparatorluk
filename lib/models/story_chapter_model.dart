/// Bir hikâye bölümündeki karar seçeneği ve oyun metriklerine etkileri.
class StoryChoice {
  final String id; // 'A' veya 'B'
  final String label;
  final String stampText;
  final String outcomeSummary;
  final String tickerHeadline;
  final double balanceDelta;
  final double radarDelta;
  final double networkDelta;
  final int prestigeDelta;
  final int intelFilesDelta;

  const StoryChoice({
    required this.id,
    required this.label,
    required this.stampText,
    required this.outcomeSummary,
    required this.tickerHeadline,
    this.balanceDelta = 0.0,
    this.radarDelta = 0.0,
    this.networkDelta = 0.0,
    this.prestigeDelta = 0,
    this.intelFilesDelta = 0,
  });
}

/// Oyundaki tek bir interaktif senaryo bölümünü temsil eder.
class StoryChapterModel {
  final String id;
  final int chapterNumber;
  final String title;
  final String subtitle;
  final String narrativeText;
  final String speakerName;
  final String speakerRole;
  final String? imagePath;
  final String triggerHint;
  final StoryChoice choiceA;
  final StoryChoice choiceB;

  const StoryChapterModel({
    required this.id,
    required this.chapterNumber,
    required this.title,
    required this.subtitle,
    required this.narrativeText,
    required this.speakerName,
    required this.speakerRole,
    this.imagePath,
    required this.triggerHint,
    required this.choiceA,
    required this.choiceB,
  });
}

/// Tamamlanan bir hikâye bölümünün karar kaydı (SharedPreferences ile saklanır).
class CompletedStoryRecord {
  final String chapterId;
  final int chapterNumber;
  final String chapterTitle;
  final String chosenChoiceId;
  final String chosenStamp;
  final String chosenLabel;
  final String outcomeSummary;
  final int completedWeek;

  const CompletedStoryRecord({
    required this.chapterId,
    required this.chapterNumber,
    required this.chapterTitle,
    required this.chosenChoiceId,
    required this.chosenStamp,
    required this.chosenLabel,
    required this.outcomeSummary,
    required this.completedWeek,
  });

  Map<String, dynamic> toJson() => {
        'chapterId': chapterId,
        'chapterNumber': chapterNumber,
        'chapterTitle': chapterTitle,
        'chosenChoiceId': chosenChoiceId,
        'chosenStamp': chosenStamp,
        'chosenLabel': chosenLabel,
        'outcomeSummary': outcomeSummary,
        'completedWeek': completedWeek,
      };

  factory CompletedStoryRecord.fromJson(Map<String, dynamic> json) {
    return CompletedStoryRecord(
      chapterId: (json['chapterId'] as String?) ?? '',
      chapterNumber: (json['chapterNumber'] as num?)?.toInt() ?? 1,
      chapterTitle: (json['chapterTitle'] as String?) ?? 'Hikâye Bölümü',
      chosenChoiceId: (json['chosenChoiceId'] as String?) ?? 'A',
      chosenStamp: (json['chosenStamp'] as String?) ?? 'KARAR',
      chosenLabel: (json['chosenLabel'] as String?) ?? '',
      outcomeSummary: (json['outcomeSummary'] as String?) ?? '',
      completedWeek: (json['completedWeek'] as num?)?.toInt() ?? 1,
    );
  }
}
