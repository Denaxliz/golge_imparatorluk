import 'dart:math';
import 'models/crisis_card_model.dart';
import '../models/luxury_asset_model.dart';
import '../models/relationship_model.dart';

/// Oyuncunun lüks varlıkları, prestiji ve aktif ilişkilerine bağlı olarak
/// tetiklenen 4 Magazin & Cemiyet hikâye krizi.
class CrisisData {
  static const CrisisCardModel yachtPaparazzi = CrisisCardModel(
    id: 'lifestyle_yacht_paparazzi',
    source: 'MAGAZİN BASINI',
    severity: CrisisSeverity.medium,
    helperContactId: 'local_boss_1',
    title: 'Paparazzi Yatta Yakaladı',
    description:
        'Göcek açıklarında süper motoryatında çekilen kareler magazin servisine sızdı. Muhabirler yarın sabah "Gizemli Patronun Lüks Gecesi" manşetiyle çıkmaya hazırlanıyor.',
    optionA: CrisisChoice(
      label: '1.400 TL sus payıyla tüm hafıza kartlarını satın al ve haberi göm.',
      stampText: 'SUSTUR',
      resultMessage:
          'Fotoğraflar yayına girmeden imha edildi; cemiyette adın gizli kaldı.',
      balanceDelta: -1400.0,
      radarDelta: -0.04,
      networkDelta: 0.03,
    ),
    optionB: CrisisChoice(
      label: 'Müdahale etme: "İyi reklam kötü reklamdan iyidir" deyip gündeme çık.',
      stampText: 'YAYINLAT',
      resultMessage:
          'Magazin manşetleri seni konuştu; şöhretin arttı ama Maliye de dikkat kesildi.',
      radarDelta: 0.08,
      networkDelta: 0.05,
      loyaltyDelta: -0.03,
    ),
  );

  static const CrisisCardModel luxuryGalleryAudit = CrisisCardModel(
    id: 'lifestyle_car_audit',
    source: 'MALİYE & TRAFİK',
    severity: CrisisSeverity.medium,
    helperContactId: 'tax_inspector',
    title: 'Lüks Galeri Denetimi',
    description:
        'İtalyan Süper Spor aracının gümrük ve plaka kayıtları Maliye\'nin dikkatini çekti. Müfettişler "Bu lüks garajın kaynağı nedir?" diyerek izahat istiyor.',
    optionA: CrisisChoice(
      label:
          '1.800 TL danışmanlık faturasıyla aracı paravan şirketin üzerine geçir.',
      stampText: 'PARAVANLA',
      resultMessage:
          'Araç kayıtları paravan şirkete aktarıldı; müfettişler dosyayı kapattı.',
      balanceDelta: -1800.0,
      radarDelta: -0.06,
      networkDelta: 0.03,
    ),
    optionB: CrisisChoice(
      label: 'Avukatlarla itiraz dilekçesi verip denetimi zamana yay.',
      stampText: 'İTİRAZ ET',
      resultMessage:
          'Süreç uzadı ama müfettişler diğer hesaplarını da mercek altına aldı.',
      radarDelta: 0.07,
      loyaltyDelta: -0.02,
    ),
  );

  static const CrisisCardModel societyGalaEncounter = CrisisCardModel(
    id: 'lifestyle_rival_gala',
    source: 'CEMİYET KULİSİ',
    severity: CrisisSeverity.critical,
    helperContactId: 'street_boss',
    title: 'Cemiyet Gecesinde Karşılaşma',
    description:
        'Boğaz\'daki kapalı yardım galasında rakiplerinle ve nüfuzlu iş insanlarıyla aynı masaya düştün. Herkesin gözü önünde servetinin kaynağından imalı sözler ediliyor.',
    optionA: CrisisChoice(
      label:
          '2.200 TL bağışla gecenin patronluğunu al ve rakipleri herkesin içinde sustur.',
      stampText: 'GÖVDE GÖSTER',
      resultMessage:
          'Tüm salon seni alkışladı! Rakiplerin masayı öfkeyle terk etti.',
      balanceDelta: -2200.0,
      radarDelta: 0.03,
      networkDelta: 0.09,
      loyaltyDelta: 0.04,
    ),
    optionB: CrisisChoice(
      label: 'Tansiyonu düşür, sessizce ayrılıp korumalarına masayı izlettir.',
      stampText: 'GERİ ÇEKİL',
      resultMessage:
          'Skandal çıkmadı ama cemiyet kulisleri geri adım attığını fısıldadı.',
      radarDelta: -0.02,
      networkDelta: -0.03,
      loyaltyDelta: -0.05,
    ),
  );

  static const CrisisCardModel exSnitchThreat = CrisisCardModel(
    id: 'lifestyle_ex_interview',
    source: 'MAGAZİN SKANDALI',
    severity: CrisisSeverity.critical,
    helperContactId: 'hacker_mert',
    title: 'Eski Sevgili İhbar Tehdidi',
    description:
        'İlgi seviyesi kritik düzeye düşen cemiyet partnerin hem savcılığa hem de magazin basınına konuşmakla tehdit ediyor: "Gizli telefonlarını ve kara defterini açıklayacağım!"',
    optionA: CrisisChoice(
      label: '2.600 TL\'lik özel tatil ve hediye paketiyle krizi tatlıya bağla.',
      stampText: 'GÖNLÜNÜ AL',
      resultMessage:
          'İhbar tehdidi geri çekildi; kulislerde sadece romantik bir barışma konuşuldu.',
      balanceDelta: -2600.0,
      radarDelta: -0.05,
      loyaltyDelta: 0.03,
    ),
    optionB: CrisisChoice(
      label: 'Avukatlarınla 600 TL masrafla tekzip ve gizlilik davası açtır.',
      stampText: 'DAVA AÇ',
      resultMessage:
          'Haber yumuşatıldı ama mahkeme dilekçeleri basının ve Maliye\'nin ilgisini çekti.',
      balanceDelta: -600.0,
      radarDelta: 0.09,
      loyaltyDelta: -0.06,
    ),
  );

  static const List<CrisisCardModel> lifestyleCrises = [
    yachtPaparazzi,
    luxuryGalleryAudit,
    societyGalaEncounter,
    exSnitchThreat,
  ];

  static bool isLifestyleCrisis(String crisisId) {
    return crisisId.startsWith('lifestyle_');
  }

  static CrisisCardModel? findById(String? id) {
    if (id == null) return null;
    for (final card in lifestyleCrises) {
      if (card.id == id) return card;
    }
    return null;
  }

  /// Mevcut oyun koşullarına uyan magazin/cemiyet hikâye krizlerinden birini seçer:
  /// - Yat + aktif ilişki => "Paparazzi Yatta Yakaladı"
  /// - Spor araba ('luxury_sport') => "Lüks Galeri Denetimi"
  /// - Prestij > 50 => "Cemiyet Gecesinde Karşılaşma"
  /// - Aktif ilişkide seviye < 20 => "Eski Sevgili İhbar Tehdidi"
  static CrisisCardModel? pickTriggeredCrisis({
    required List<LuxuryAssetModel> luxuryAssets,
    required List<RelationshipModel> relationships,
    required int totalPrestige,
    required Set<String> seenIds,
    required Random random,
    double triggerChance = 0.48,
  }) {
    final ownsYacht = luxuryAssets
        .any((a) => a.categoryType == LuxuryCategory.yacht && a.isOwned);
    final ownsSportCar =
        luxuryAssets.any((a) => a.id == 'luxury_sport' && a.isOwned);
    final hasActiveRelationship = relationships.any((r) => r.isDating);
    final hasCriticalRelationship = relationships.any(
      (r) => r.isDating && r.relationshipLevel < 20,
    );

    final eligible = <CrisisCardModel>[];
    if (ownsYacht && hasActiveRelationship) {
      eligible.add(yachtPaparazzi);
    }
    if (ownsSportCar) {
      eligible.add(luxuryGalleryAudit);
    }
    if (totalPrestige > 50) {
      eligible.add(societyGalaEncounter);
    }
    if (hasCriticalRelationship) {
      eligible.add(exSnitchThreat);
    }

    if (eligible.isEmpty) return null;

    final unseen = eligible.where((c) => !seenIds.contains(c.id)).toList();
    final effectiveChance = unseen.isNotEmpty
        ? (triggerChance + 0.14).clamp(0.0, 0.90)
        : triggerChance * 0.65;

    if (random.nextDouble() > effectiveChance) return null;

    final pool = unseen.isNotEmpty ? unseen : eligible;
    return pool[random.nextInt(pool.length)];
  }
}
