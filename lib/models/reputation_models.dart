import 'package:material_ui/material_ui.dart';
import '../services/localization_service.dart';

/// Tek seferlik yüksek sermaye ile yaptırılabilen kalıcı kamu / hayır eseri.
class PublicWorkModel {
  final String id;
  final String title;
  final String subtitle;
  final double buildCost;
  final int reputationBonus; // Tek seferlik İtibar (+15/+20/+25)
  final double radarGainReduction; // Kalıcı Radar artışı indirimi (0.06 -> -%6)
  final double weeklyRadarDrop; // Her hafta pasif Radar düşüşü (0.01 -> -%1/hf)
  final IconData icon;
  final Color accentColor;
  final String? imagePath;

  const PublicWorkModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.buildCost,
    required this.reputationBonus,
    required this.radarGainReduction,
    required this.weeklyRadarDrop,
    required this.icon,
    required this.accentColor,
    this.imagePath,
  });

  String get localizedTitle =>
      LocalizationService.instance.t('${id}_title');

  String get localizedSubtitle =>
      LocalizationService.instance.t('${id}_sub');
}

/// Hayırseverlik & Vakıf (Temiz Yüz) kamu eserleri kataloğu.
class PublicWorkCatalog {
  static const List<PublicWorkModel> allWorks = [
    PublicWorkModel(
      id: 'work_library',
      title: 'Halk Kütüphanesi & Etüt Merkezi',
      subtitle: 'Gençlere ücretsiz çalışma alanı • Basında güçlü olumlu algı',
      buildCost: 8500.0,
      reputationBonus: 15,
      radarGainReduction: 0.06,
      weeklyRadarDrop: 0.01,
      icon: Icons.local_library_rounded,
      accentColor: Color(0xFF38BDF8),
      imagePath: 'assets/images/1-halk-kutuphanesi-ve-etut-merkezi.jpg',
    ),
    PublicWorkModel(
      id: 'work_mosque',
      title: 'Tarihi Cami & Aşevi Restorasyonu',
      subtitle: 'Mahallede her gün sıcak yemek • Yerel otoritelerin saygısını kazanır',
      buildCost: 16000.0,
      reputationBonus: 20,
      radarGainReduction: 0.09,
      weeklyRadarDrop: 0.015,
      icon: Icons.mosque_rounded,
      accentColor: Color(0xFF4ADE80),
      imagePath: 'assets/images/2-tarihi-cami-ve-asevi-restorasyonu.jpg',
    ),
    PublicWorkModel(
      id: 'work_school',
      title: 'Meslek Lisesi & Spor Kompleksi',
      subtitle: 'Şehir çapında prestijli eğitim bağışı • Devlet nezdinde temiz yüz',
      buildCost: 28000.0,
      reputationBonus: 25,
      radarGainReduction: 0.12,
      weeklyRadarDrop: 0.02,
      icon: Icons.school_rounded,
      accentColor: Color(0xFFD4AF37),
      imagePath: 'assets/images/3-meslek-lisesi-ve-spor-kompleksi.jpg',
    ),
  ];

  static PublicWorkModel? findById(String id) {
    for (final w in allWorks) {
      if (w.id == id) return w;
    }
    return null;
  }
}

/// Oyuncunun Hayırseverlik, İtibar (Temiz Yüz) ve Vakıf durumunu tutan model.
/// Eski kayıtlarla tam uyumludur; eksik alanlar varsayılan değerlerle yüklenir.
class PhilanthropyStateModel {
  static const double foundationCost = 35000.0;
  static const int foundationReputationBonus = 20;
  static const double scholarshipWeeklyCostEach = 250.0;
  static const int maxScholarships = 10;

  int philanthropyScore; // 0..100 arası İtibar / Hayırseverlik puanı
  bool hasFoundation; // Yardım Vakfı kurulu mu?
  int activeScholarshipCount; // Aktif öğrenci bursu sayısı (0..10)
  List<String> builtPublicWorks; // Yaptırılan Okul / Cami / Kütüphane ID'leri

  PhilanthropyStateModel({
    int philanthropyScore = 0,
    this.hasFoundation = false,
    int activeScholarshipCount = 0,
    List<String>? builtPublicWorks,
  })  : philanthropyScore = philanthropyScore.clamp(0, 100),
        activeScholarshipCount =
            activeScholarshipCount.clamp(0, maxScholarships),
        builtPublicWorks = List<String>.from(builtPublicWorks ?? const []);

  bool hasBuiltWork(String workId) => builtPublicWorks.contains(workId);

  /// Aktif öğrenci burslarının haftalık toplam sabit gideri.
  double get totalWeeklyScholarshipCost =>
      activeScholarshipCount * scholarshipWeeklyCostEach;

  /// Yaptırılan kamu eserlerinin kalıcı Radar artışı çarpanı (maks -%25).
  double get permanentRadarGainMultiplier {
    double reduction = 0.0;
    for (final id in builtPublicWorks) {
      final work = PublicWorkCatalog.findById(id);
      if (work != null) reduction += work.radarGainReduction;
    }
    return (1.0 - reduction).clamp(0.75, 1.0);
  }

  /// Yaptırılan kamu eserlerinin her hafta sağladığı pasif Radar düşüşü.
  double get weeklyPassiveRadarDrop {
    double drop = 0.0;
    for (final id in builtPublicWorks) {
      final work = PublicWorkCatalog.findById(id);
      if (work != null) drop += work.weeklyRadarDrop;
    }
    return drop.clamp(0.0, 0.05);
  }

  /// Aktif öğrenci burslarının haftalık Sadakat artışı (burs başına +%0.8, maks +%5).
  double get weeklyLoyaltyBonus =>
      (activeScholarshipCount * 0.008).clamp(0.0, 0.05);

  /// Aktif öğrenci bursları ve vakfın haftalık İtibar artışı.
  int get weeklyReputationGain {
    int gain = activeScholarshipCount > 0
        ? ((activeScholarshipCount + 1) ~/ 2).clamp(1, 5)
        : 0;
    if (hasFoundation) gain += 1;
    return gain;
  }

  /// Yardım Vakfı kuruluysa Mali Müşavir / Banka üzerinden yasal aklama limiti +%45 artar.
  double get launderingCapacityMultiplier => hasFoundation ? 1.45 : 1.0;

  /// Yardım Vakfı kuruluysa yasal aklama komisyonu ek %1.5 düşer.
  double get launderingFeeDiscount => hasFoundation ? 0.015 : 0.0;

  /// Hayırseverlik puanına göre kamuoyundaki "Temiz Yüz" unvanı.
  String get publicTitle {
    final loc = LocalizationService.instance;
    if (philanthropyScore >= 90) return loc.t('phil_rank_5');
    if (philanthropyScore >= 70) return loc.t('phil_rank_4');
    if (philanthropyScore >= 45) return loc.t('phil_rank_3');
    if (philanthropyScore >= 20) return loc.t('phil_rank_2');
    return loc.t('phil_rank_1');
  }

  Map<String, dynamic> toJson() => {
        'philanthropyScore': philanthropyScore,
        'hasFoundation': hasFoundation,
        'activeScholarshipCount': activeScholarshipCount,
        'builtPublicWorks': builtPublicWorks,
      };

  factory PhilanthropyStateModel.fromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return PhilanthropyStateModel();
    return PhilanthropyStateModel(
      philanthropyScore: (raw['philanthropyScore'] as num?)?.toInt() ?? 0,
      hasFoundation: (raw['hasFoundation'] as bool?) ?? false,
      activeScholarshipCount:
          (raw['activeScholarshipCount'] as num?)?.toInt() ?? 0,
      builtPublicWorks: List<String>.from(
        (raw['builtPublicWorks'] as List<dynamic>?) ?? const [],
      ),
    );
  }
}
