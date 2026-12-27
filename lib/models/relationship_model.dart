import 'package:material_ui/material_ui.dart';

/// İlişkide olunan karakterlerle yapılabilecek etkileşim türleri.
enum RelationshipInteractionType {
  dinner,
  giftJewelry,
  spendTimeAp,
  yachtTrip,
}

/// Cemiyet ve hikâye simülasyonundaki tek bir ilişki karakterini temsil eder.
class RelationshipModel {
  static const int activePerkThreshold = 70;
  static const double startDatingCost = 850.0;
  static const double dinnerCost = 450.0;
  static const double yachtTripCost = 1500.0;

  final String id;
  final String name;
  final String title;
  final String description;
  final double upkeepCost;
  final int prestigeBonus;
  final String perkDescription;
  final String imagePath;
  final double tabloidRisk; // 0.0 - 1.0 (ihmal edilince magazin krizi olasılığı)
  final Color accentColor;
  final IconData icon;

  bool isDating;
  int relationshipLevel; // 0..100
  int weeksNeglected;
  int lastInteractionWeek;
  int lastDinnerWeek;
  int lastGiftWeek;

  RelationshipModel({
    required this.id,
    required this.name,
    required this.title,
    required this.description,
    required this.upkeepCost,
    required this.prestigeBonus,
    required this.perkDescription,
    required this.imagePath,
    required this.tabloidRisk,
    required this.accentColor,
    required this.icon,
    this.isDating = false,
    int relationshipLevel = 35,
    this.weeksNeglected = 0,
    this.lastInteractionWeek = 0,
    this.lastDinnerWeek = 0,
    this.lastGiftWeek = 0,
  }) : relationshipLevel = relationshipLevel.clamp(0, 100);

  // Geriye dönük uyumluluk getter'ları
  String get profession => title;
  String get story => description;
  String get perkSummary => perkDescription;
  int get bonusPrestigeWhenHigh => prestigeBonus;
  double get affection => relationshipLevel.toDouble();
  set affection(double value) {
    relationshipLevel = value.round().clamp(0, 100);
  }

  /// İlgi %70 ve üzerindeyken karakterin özel haftalık avantajı aktif olur.
  bool get isPerkActive => isDating && relationshipLevel >= activePerkThreshold;

  /// Seviye %20 altındaysa veya uzun süre ihmal edildiyse magazin/ihbar uyarısı verir.
  bool get isNeglectedWarning =>
      isDating && (relationshipLevel < 20 || weeksNeglected >= 2);

  double get affectionFraction => (relationshipLevel / 100.0).clamp(0.0, 1.0);

  String get tabloidRiskLabel {
    if (tabloidRisk >= 0.35) return 'Yüksek Magazin Riski';
    if (tabloidRisk >= 0.22) return 'Orta Magazin Riski';
    return 'Düşük Magazin Riski';
  }

  Map<String, dynamic> toStateJson() => {
        'isDating': isDating,
        'relationshipLevel': relationshipLevel,
        'affection': relationshipLevel,
        'weeksNeglected': weeksNeglected,
        'lastInteractionWeek': lastInteractionWeek,
        'lastDinnerWeek': lastDinnerWeek,
        'lastGiftWeek': lastGiftWeek,
      };

  void applyStateJson(Map<String, dynamic> json) {
    isDating = (json['isDating'] as bool?) ?? false;
    final rawLevel =
        (json['relationshipLevel'] as num?) ?? (json['affection'] as num?);
    relationshipLevel = (rawLevel?.round() ?? 35).clamp(0, 100);
    weeksNeglected = (json['weeksNeglected'] as num?)?.toInt() ?? 0;
    lastInteractionWeek = (json['lastInteractionWeek'] as num?)?.toInt() ?? 0;
    lastDinnerWeek = (json['lastDinnerWeek'] as num?)?.toInt() ?? 0;
    lastGiftWeek = (json['lastGiftWeek'] as num?)?.toInt() ?? 0;
  }
}

/// Oyundaki 4 görselli cemiyet karakterini oluşturur.
/// Mevcut kayıt uyumluluğu için karakter ID'leri sabit tutulur.
class RelationshipCatalog {
  static List<RelationshipModel> createInitialRelationships() {
    return [
      RelationshipModel(
        id: 'rel_businesswoman',
        name: 'Selin Arslan',
        title: 'Holding Başkan Yardımcısı',
        description:
            'Boğaz\'daki büyük finans çevrelerinin güvenini kazanmış soğukkanlı bir yatırımcı. Yalnızca kazananlarla masaya oturur.',
        upkeepCost: 380.0,
        prestigeBonus: 80,
        perkDescription:
            'Sermaye & İhale Fırsatları • +80 Prestij • İlgi %70+: Haftalık +650 TL Gelir',
        imagePath: 'assets/images/rel_businesswoman.jpg',
        tabloidRisk: 0.22,
        accentColor: const Color(0xFFD4AF37),
        icon: Icons.business_center_rounded,
      ),
      RelationshipModel(
        id: 'rel_journalist',
        name: 'Defne Karaca',
        title: 'Araştırmacı Gazeteci',
        description:
            'Gece vardiyasında dosya biriktiren inatçı bir muhabir. Rakiplerin hamlelerini herkesten önce öğrenir.',
        upkeepCost: 90.0,
        prestigeBonus: 25,
        perkDescription:
            'Kriz Öncesi Sızıntı & +Ağ • İlgi %70+: Radar -%3/hf ve 4 haftada +1 Şantaj Dosyası',
        imagePath: 'assets/images/rel_journalist.jpg',
        tabloidRisk: 0.25,
        accentColor: const Color(0xFF38BDF8),
        icon: Icons.newspaper_rounded,
      ),
      RelationshipModel(
        id: 'rel_lawyer',
        name: 'Av. Maya Demir',
        title: 'Kurumsal Avukat',
        description:
            'İstanbul\'un en zorlu davalarını sessizce kapatan hukukçu. Soruşturma ve cezaevi riskinde en güçlü kalkanın.',
        upkeepCost: 220.0,
        prestigeBonus: 45,
        perkDescription:
            '-Radar & Yasal Koruma • +45 Prestij • İlgi %70+: Haftalık Radar -%2 ve Sadakat +%2',
        imagePath: 'assets/images/rel_lawyer.jpg',
        tabloidRisk: 0.16,
        accentColor: const Color(0xFFC084FC),
        icon: Icons.gavel_rounded,
      ),
      RelationshipModel(
        id: 'rel_model',
        name: 'Ece Yalçın',
        title: 'Cemiyet & Gala',
        description:
            'Boğaz galalarının aranan ismi. Kapalı kapılar ardındaki elit davetlere giriş bileti.',
        upkeepCost: 150.0,
        prestigeBonus: 35,
        perkDescription:
            '+İtibar & +Ağ Bağlantıları • +35 Prestij • İlgi %70+: Haftalık Gölge Ağı +%1',
        imagePath: 'assets/images/rel_model.jpg',
        tabloidRisk: 0.40,
        accentColor: const Color(0xFFF472B6),
        icon: Icons.auto_awesome_rounded,
      ),
    ];
  }
}
