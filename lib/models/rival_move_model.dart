/// Rakip gölge ailenin haftalık hamle türlerini tanımlar.
enum RivalMoveType {
  none,
  marketManipulation,
  radarSabotage,
  incomeSkim,
}

extension RivalMoveTypeExtension on RivalMoveType {
  String get storageKey {
    switch (this) {
      case RivalMoveType.none:
        return 'none';
      case RivalMoveType.marketManipulation:
        return 'market_manipulation';
      case RivalMoveType.radarSabotage:
        return 'radar_sabotage';
      case RivalMoveType.incomeSkim:
        return 'income_skim';
    }
  }

  static RivalMoveType fromStorageKey(String? key) {
    switch (key) {
      case 'market_manipulation':
        return RivalMoveType.marketManipulation;
      case 'radar_sabotage':
        return RivalMoveType.radarSabotage;
      case 'income_skim':
        return RivalMoveType.incomeSkim;
      default:
        return RivalMoveType.none;
    }
  }
}

/// Rakip gölge ailenin ("Kuzgun Ailesi") bir haftada gerçekleştirdiği hamleyi temsil eder.
class RivalMoveModel {
  static const String defaultFamilyName = 'Kuzgun Ailesi';

  final int week;
  final String familyName;
  final RivalMoveType type;
  final String title;
  final String description;
  final String tickerHeadline;
  final double radarDelta;
  final double incomePenalty;
  final String? affectedAssetId;
  final String? affectedAssetName;
  final double assetPriceMultiplier;

  const RivalMoveModel({
    required this.week,
    this.familyName = defaultFamilyName,
    required this.type,
    required this.title,
    required this.description,
    required this.tickerHeadline,
    this.radarDelta = 0.0,
    this.incomePenalty = 0.0,
    this.affectedAssetId,
    this.affectedAssetName,
    this.assetPriceMultiplier = 1.0,
  });

  /// Rakip aile o hafta aktif bir sabotaj/hamle yaptıysa true döner.
  bool get isHostileAction => type != RivalMoveType.none;

  Map<String, dynamic> toJson() => {
        'week': week,
        'familyName': familyName,
        'type': type.storageKey,
        'title': title,
        'description': description,
        'tickerHeadline': tickerHeadline,
        'radarDelta': radarDelta,
        'incomePenalty': incomePenalty,
        'affectedAssetId': affectedAssetId,
        'affectedAssetName': affectedAssetName,
        'assetPriceMultiplier': assetPriceMultiplier,
      };

  factory RivalMoveModel.fromJson(Map<String, dynamic> json) {
    return RivalMoveModel(
      week: (json['week'] as num?)?.toInt() ?? 1,
      familyName: (json['familyName'] as String?) ?? defaultFamilyName,
      type: RivalMoveTypeExtension.fromStorageKey(json['type'] as String?),
      title: (json['title'] as String?) ?? 'Sessiz Gözlem',
      description: (json['description'] as String?) ??
          'Kuzgun Ailesi bu hafta doğrudan bir hamle yapmadı.',
      tickerHeadline: (json['tickerHeadline'] as String?) ??
          'Kuzgun Ailesi kulislerde yeni hamlesini planlıyor.',
      radarDelta: (json['radarDelta'] as num?)?.toDouble() ?? 0.0,
      incomePenalty: (json['incomePenalty'] as num?)?.toDouble() ?? 0.0,
      affectedAssetId: json['affectedAssetId'] as String?,
      affectedAssetName: json['affectedAssetName'] as String?,
      assetPriceMultiplier:
          (json['assetPriceMultiplier'] as num?)?.toDouble() ?? 1.0,
    );
  }
}
