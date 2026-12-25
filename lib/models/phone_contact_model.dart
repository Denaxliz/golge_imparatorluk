import 'package:material_ui/material_ui.dart';
import '../data/character_dialogues_seed.dart';
import 'advisor_model.dart';

/// Oyun içi akıllı telefon ekranlarında kullanılan görsel dosya yolları.
/// Görsel dosya henüz assets/images/ altında yoksa errorBuilder ile koyu altın
/// yer tutucu gösterilir.
class PhoneAssets {
  static const String wallpaper = 'assets/images/phone_bg.jpg';
  static const String kemalAvatar = 'assets/images/char_kemal.jpg';
  static const String aylinAvatar = 'assets/images/char_aylin.jpg';
  static const String kuzgunAvatar = 'assets/images/char_kuzgun.jpg';
  static const String serdarAvatar = 'assets/images/char_serdar.jpg';
  static const String selinArslanAvatar = 'assets/images/rel_businesswoman.jpg';
  static const String defneKaracaAvatar = 'assets/images/rel_journalist.jpg';
  static const String mayaDemirAvatar = 'assets/images/rel_lawyer.jpg';
  static const String eceYalcinAvatar = 'assets/images/rel_model.jpg';
  static const String operasyonHattiAvatar = 'assets/images/operasyon_hatti.png';
}

/// Akıllı telefon rehberindeki bir kişi / şifreli hat kaydı.
class PhoneContactModel {
  final String id;
  final String name;
  final String role;
  final String phoneNumber;
  final String story;
  final String effectBadge;
  final String? avatarPath;
  final String? fallbackAvatarPath;
  final Color accentColor;
  final IconData icon;
  final bool isAdvisor;

  // Arama ekranındaki şifreli görüşme metni ve etkileri
  final String incomingReason;
  final String callDialogue;
  final String acceptButtonLabel;
  final String acceptEffectSummary;
  final String acceptOutcomeNote;
  final String declineOutcomeNote;

  final double acceptBalanceDelta;
  final double acceptRadarDelta;
  final double acceptNetworkDelta;
  final int acceptIntelDelta;
  final String? relationshipId;
  final int acceptRelationshipDelta;
  final double declineRadarDelta;
  final double declineNetworkDelta;

  const PhoneContactModel({
    required this.id,
    required this.name,
    required this.role,
    required this.phoneNumber,
    required this.story,
    required this.effectBadge,
    this.avatarPath,
    this.fallbackAvatarPath,
    required this.accentColor,
    required this.icon,
    this.isAdvisor = false,
    required this.incomingReason,
    required this.callDialogue,
    required this.acceptButtonLabel,
    required this.acceptEffectSummary,
    required this.acceptOutcomeNote,
    required this.declineOutcomeNote,
    this.acceptBalanceDelta = 0.0,
    this.acceptRadarDelta = 0.0,
    this.acceptNetworkDelta = 0.0,
    this.acceptIntelDelta = 0,
    this.relationshipId,
    this.acceptRelationshipDelta = 0,
    this.declineRadarDelta = 0.0,
    this.declineNetworkDelta = 0.0,
  });

  /// Mevcut kişi profilini koruyarak arama diyaloğunu ve etkilerini
  /// seçilen taze senaryoyla değiştirir.
  PhoneContactModel withScenario(PhoneCallScenario scenario) {
    return PhoneContactModel(
      id: id,
      name: name,
      role: role,
      phoneNumber: phoneNumber,
      story: story,
      effectBadge: effectBadge,
      avatarPath: avatarPath,
      fallbackAvatarPath: fallbackAvatarPath,
      accentColor: accentColor,
      icon: icon,
      isAdvisor: isAdvisor,
      incomingReason: scenario.incomingReason,
      callDialogue: scenario.callDialogue,
      acceptButtonLabel: scenario.acceptButtonLabel,
      acceptEffectSummary: scenario.acceptEffectSummary,
      acceptOutcomeNote: scenario.acceptOutcomeNote,
      declineOutcomeNote: scenario.declineOutcomeNote,
      acceptBalanceDelta: scenario.acceptBalanceDelta,
      acceptRadarDelta: scenario.acceptRadarDelta,
      acceptNetworkDelta: scenario.acceptNetworkDelta,
      acceptIntelDelta: scenario.acceptIntelDelta,
      relationshipId: scenario.relationshipId ?? relationshipId,
      acceptRelationshipDelta: scenario.acceptRelationshipDelta,
      declineRadarDelta: scenario.declineRadarDelta,
      declineNetworkDelta: scenario.declineNetworkDelta,
    );
  }
}

/// Bir telefon çağrısının (Yanıtla / Reddet) oyuna uygulanacak sonucu.
class PhoneCallOutcome {
  final PhoneContactModel contact;
  final bool accepted;
  final String summaryNote;
  final double balanceDelta;
  final double radarDelta;
  final double networkDelta;
  final int intelDelta;
  final String? relationshipId;
  final int relationshipDelta;

  const PhoneCallOutcome({
    required this.contact,
    required this.accepted,
    required this.summaryNote,
    this.balanceDelta = 0.0,
    this.radarDelta = 0.0,
    this.networkDelta = 0.0,
    this.intelDelta = 0,
    this.relationshipId,
    this.relationshipDelta = 0,
  });
}

/// Çağrı kaydı satırı.
class PhoneCallLogEntry {
  final String contactId;
  final String contactName;
  final String phoneNumber;
  final String statusLabel;
  final bool wasAccepted;
  final String timeLabel;
  final Color accentColor;

  const PhoneCallLogEntry({
    required this.contactId,
    required this.contactName,
    required this.phoneNumber,
    required this.statusLabel,
    required this.wasAccepted,
    required this.timeLabel,
    required this.accentColor,
  });
}

/// Rehber kişilerini, telefon numaralarını ve avatar eşleştirmelerini üreten katalog.
class PhoneDirectoryCatalog {
  static List<PhoneContactModel> buildContacts({
    required List<AdvisorModel> advisors,
  }) {
    final baseContacts = <PhoneContactModel>[
      // 1. Selin Arslan (rel_businesswoman.jpg)
      const PhoneContactModel(
        id: 'selin_arslan',
        name: 'Selin Arslan',
        role: 'Holding Başkan Yardımcısı',
        phoneNumber: '0500 318 44 10',
        story:
            'Boğaz\'daki büyük finans çevrelerinin güvenini kazanmış soğukkanlı bir yatırımcı. Yalnızca kazananlarla masaya oturur.',
        effectBadge: '+Piyasa / +Gelir',
        avatarPath: PhoneAssets.selinArslanAvatar,
        accentColor: Color(0xFFD4AF37),
        icon: Icons.business_center_rounded,
        incomingReason: 'Kapalı Sermaye & İhale Fırsatı',
        callDialogue:
            '"Selam, Boğaz fonundan kısa vadeli bir likidite çıkışı var. Hemen pozisyon alırsan bu haftaki komisyon payını doğrudan kasana aktarabilirim."',
        acceptButtonLabel: 'Fırsatı Değerlendir',
        acceptEffectSummary: '+1.200 TL • +Ağ %2 • Radar +%1 • Selin +6',
        acceptOutcomeNote:
            'Selin Arslan ile ortak işlem tamamlandı: +1.200 TL, +Ağ %2.',
        declineOutcomeNote:
            'Selin: "Temkinli kalmanı anlıyorum; bir sonraki masada görüşürüz."',
        acceptBalanceDelta: 1200.0,
        acceptNetworkDelta: 0.02,
        acceptRadarDelta: 0.01,
        relationshipId: 'rel_businesswoman',
        acceptRelationshipDelta: 6,
      ),
      // 2. Defne Karaca (rel_journalist.jpg)
      const PhoneContactModel(
        id: 'defne_karaca',
        name: 'Defne Karaca',
        role: 'Araştırmacı Gazeteci',
        phoneNumber: '0500 605 22 87',
        story:
            'Gece vardiyasında dosya biriktiren inatçı bir muhabir. Rakiplerin hamlelerini herkesten önce öğrenir.',
        effectBadge: 'Sızıntı & +Ağ',
        avatarPath: PhoneAssets.defneKaracaAvatar,
        accentColor: Color(0xFF38BDF8),
        icon: Icons.newspaper_rounded,
        incomingReason: 'Kriz Öncesi Sızıntı & Rakip Kulis',
        callDialogue:
            '"Gece masasına rakiplerinin yeni hamlesiyle ilgili sıcak bir dosya düştü. Küçük bir masraf karşılığında kopyasını ilk sana geçeyim."',
        acceptButtonLabel: 'Dosyayı Satın Al',
        acceptEffectSummary: '-400 TL • +Ağ %3 • +1 Şantaj • Defne +6',
        acceptOutcomeNote:
            'Defne Karaca sızıntıyı aktardı: +Ağ %3 ve +1 Şantaj Dosyası.',
        declineOutcomeNote:
            'Defne notunu kapattı; ekstra masraf yapmadın.',
        acceptBalanceDelta: -400.0,
        acceptNetworkDelta: 0.03,
        acceptIntelDelta: 1,
        relationshipId: 'rel_journalist',
        acceptRelationshipDelta: 6,
      ),
      // 3. Av. Maya Demir (rel_lawyer.jpg)
      const PhoneContactModel(
        id: 'maya_demir',
        name: 'Av. Maya Demir',
        role: 'Kurumsal Avukat',
        phoneNumber: '0500 774 09 15',
        story:
            'İstanbul\'un en zorlu davalarını sessizce kapatan hukukçu. Soruşturma ve cezaevi riskinde en güçlü kalkanın.',
        effectBadge: '-Radar & Yasal Kalkan',
        avatarPath: PhoneAssets.mayaDemirAvatar,
        accentColor: Color(0xFFC084FC),
        icon: Icons.gavel_rounded,
        incomingReason: 'Önleyici Hukuk & Radar Kalkanı',
        callDialogue:
            '"Adliye kulislerinde şirket kayıtlarınla ilgili bir tarama konuşuluyor. Önleyici dilekçe ve paravan evraklarını hemen düzenleyelim mi?"',
        acceptButtonLabel: 'Kalkanı Aktifleştir',
        acceptEffectSummary: '-350 TL • Radar -%4 • Maya +6',
        acceptOutcomeNote:
            'Av. Maya Demir kayıtları temizledi: Radar -%4, İlgi +6.',
        declineOutcomeNote:
            'Maya: "Dosyaları hazır bekletiyorum, acil olursa hemen ara."',
        acceptBalanceDelta: -350.0,
        acceptRadarDelta: -0.04,
        relationshipId: 'rel_lawyer',
        acceptRelationshipDelta: 6,
      ),
      // 4. Ece Yalçın (rel_model.jpg)
      const PhoneContactModel(
        id: 'ece_yalcin',
        name: 'Ece Yalçın',
        role: 'Cemiyet & Gala',
        phoneNumber: '0500 882 31 07',
        story:
            'Boğaz galalarının aranan ismi. Kapalı kapılar ardındaki elit davetlere giriş bileti.',
        effectBadge: '+İtibar & +Ağ',
        avatarPath: PhoneAssets.eceYalcinAvatar,
        accentColor: Color(0xFFF472B6),
        icon: Icons.auto_awesome_rounded,
        incomingReason: 'Boğaz Galası & Elit Davet',
        callDialogue:
            '"Bu gece Boğaz\'daki kapalı davette tüm büyük oyuncular bir arada olacak. Yanımda görünürsen elit çevrelerde adını tek gecede duyurursun."',
        acceptButtonLabel: 'Galaya Katıl',
        acceptEffectSummary: '-450 TL • +Ağ %3 • Ece +8',
        acceptOutcomeNote:
            'Ece Yalçın ile gecenin gözdesi oldun: +Ağ %3 ve İlgi +8.',
        declineOutcomeNote:
            'Çağrıyı meşgule aldın; kameralardan uzak kaldın (Radar -%1).',
        acceptBalanceDelta: -450.0,
        acceptNetworkDelta: 0.03,
        relationshipId: 'rel_model',
        acceptRelationshipDelta: 8,
        declineRadarDelta: -0.01,
      ),
      // 5. Aylin Soydan (char_aylin.jpg)
      const PhoneContactModel(
        id: 'aylin',
        name: 'Aylin Soydan',
        role: 'Ünlü Manken • Medya İkonu',
        phoneNumber: '0500 541 28 90',
        story:
            'Podyum ve magazin dünyasının gözde yüzü. Tek bir fotoğraf karesiyle tüm şehrin gündemini değiştirebilir.',
        effectBadge: '+Prestij & Magazin',
        avatarPath: PhoneAssets.aylinAvatar,
        fallbackAvatarPath: PhoneAssets.eceYalcinAvatar,
        accentColor: Color(0xFFF472B6),
        icon: Icons.star_rounded,
        incomingReason: 'VIP Defile & Medya Kulisi',
        callDialogue:
            '"Bu geceki özel davette basın ordusu olacak. Ön masada yanımda oturursan adın yarın tüm manşetlerde saygıyla anılır."',
        acceptButtonLabel: 'Davete Katıl',
        acceptEffectSummary: '-400 TL • +Ağ %2 • İlgi +7',
        acceptOutcomeNote:
            'Aylin Soydan ile geceye damga vurdun: +Ağ %2 ve İlgi +7.',
        declineOutcomeNote:
            'Çağrıyı meşgule aldın; kameralardan uzak kaldın (Radar -%1).',
        acceptBalanceDelta: -400.0,
        acceptNetworkDelta: 0.02,
        relationshipId: 'rel_model',
        acceptRelationshipDelta: 7,
        declineRadarDelta: -0.01,
      ),
      // 6. Kör Kemal (char_kemal.jpg)
      const PhoneContactModel(
        id: 'kemal',
        name: 'Kör Kemal',
        role: 'Yeraltı Muhbiri • Sokak Ağı',
        phoneNumber: '0500 412 19 04',
        story:
            'Arka sokakların ve liman sevkiyatlarının sessiz gözü. Şehirde kıpırdayan her kasadan haberi olur.',
        effectBadge: 'Sokak İstihbaratı',
        avatarPath: PhoneAssets.kemalAvatar,
        accentColor: Color(0xFF4ADE80),
        icon: Icons.visibility_rounded,
        incomingReason: 'Acil Sokak İstihbaratı',
        callDialogue:
            '"Patron, hat temiz. Liman arkasındaki sevkiyat listesi elime geçti; küçük bir pay gönderirsen sokak bağlantılarımızı hemen genişletirim."',
        acceptButtonLabel: 'Muhbiri Ödüllendir',
        acceptEffectSummary: '-350 TL • +Ağ %3 • Radar -%2',
        acceptOutcomeNote:
            'Kör Kemal bilgileri paylaştı: +Ağ %3 ve Radar -%2.',
        declineOutcomeNote:
            'Çağrı reddedildi. Kemal hattı kapattı (Radar -%1).',
        acceptBalanceDelta: -350.0,
        acceptNetworkDelta: 0.03,
        acceptRadarDelta: -0.02,
        declineRadarDelta: -0.01,
      ),
      // 6. Kuzgun Ailesi
      const PhoneContactModel(
        id: 'kuzgun',
        name: 'Kuzgun Ailesi',
        role: 'Rakip Gölge Oluşum',
        phoneNumber: 'Gizli Hat • #01',
        story:
            'Şehrin eski karanlık karteli. Yükselişini yakından izliyor ve her zayıf anını kolluyorlar.',
        effectBadge: 'Rakip Baskısı',
        avatarPath: PhoneAssets.kuzgunAvatar,
        accentColor: Color(0xFFFF4D4F),
        icon: Icons.warning_amber_rounded,
        incomingReason: 'Şifreli Tehdit Hattı',
        callDialogue:
            '"Bölgemizde fazla hızlı büyüyorsun. Ya küçük bir iyi niyet payı bırakıp masaya oturursun ya da yarın piyasada sert bir rüzgâr eser."',
        acceptButtonLabel: 'Sert Karşılık Ver',
        acceptEffectSummary: '+Ağ %3 • Radar +%2',
        acceptOutcomeNote:
            'Kuzgunlara geri adım atmadın: Yeraltında itibar +Ağ %3.',
        declineOutcomeNote:
            'Gizli hattı yüzlerine kapattın; sessiz kaldığın için Radar -%1.',
        acceptNetworkDelta: 0.03,
        acceptRadarDelta: 0.02,
        declineRadarDelta: -0.01,
      ),
    ];

    final hasHiredSerdar =
        advisors.any((a) => a.id == 'adv_accountant' && a.isHired);
    if (!hasHiredSerdar) {
      baseContacts.add(
        const PhoneContactModel(
          id: 'serdar_ozturk',
          name: 'Serdar Öztürk',
          role: 'Mali Müşavir • Vergi & Aklama',
          phoneNumber: '0500 294 61 30',
          story:
              'Karmaşık şirket bilançolarını ve paravan hatları ustalıkla yöneten deneyimli mali müşavir.',
          effectBadge: 'Aklama & -Radar',
          avatarPath: PhoneAssets.serdarAvatar,
          accentColor: Color(0xFF4ADE80),
          icon: Icons.calculate_rounded,
          incomingReason: 'Mali Danışmanlık & Evrak Kontrolü',
          callDialogue:
              '"Patron, hesap akışlarını gözden geçirdim. Küçük bir düzenlemeyle vergi incelemesi riskini azaltıp nakit akışını rahatlatabiliriz."',
          acceptButtonLabel: 'Evrakları Düzenle',
          acceptEffectSummary: '-250 TL • Radar -%3 • +Ağ %1',
          acceptOutcomeNote:
              'Serdar Öztürk hesapları temizledi: Radar -%3, +Ağ %1.',
          declineOutcomeNote:
              'Serdar: "Hazırım patron, ihtiyacın olduğunda araman yeterli."',
          acceptBalanceDelta: -250.0,
          acceptRadarDelta: -0.03,
          acceptNetworkDelta: 0.01,
        ),
      );
    }

    int advisorCode = 101;
    for (final adv in advisors) {
      if (!adv.isHired) continue;
      baseContacts.add(
        PhoneContactModel(
          id: 'adv_${adv.id}',
          name: adv.name,
          role: '${adv.roleTitle} (Sv.${adv.level})',
          phoneNumber: 'Kurmay Hat • #$advisorCode',
          story: adv.currentEffectText,
          effectBadge: 'Kurmay Desteği',
          avatarPath: adv.imagePath,
          accentColor: adv.accentColor,
          icon: adv.icon,
          isAdvisor: true,
          incomingReason: 'Kurmay Durum Raporu',
          callDialogue:
              '"Patron, ${adv.roleTitle} masası hazır. Haftalık operasyonlarda sana destek olmak için ek koordinasyon başlatabilirim."',
          acceptButtonLabel: 'Koordinasyonu Başlat',
          acceptEffectSummary: adv.role == AdvisorRole.legalMole
              ? '+1 Şantaj Dosyası • -500 TL'
              : 'Radar -%2 • +Ağ %1',
          acceptOutcomeNote: adv.role == AdvisorRole.legalMole
              ? '${adv.name} gizli bir dosya sızdırdı (+1 Şantaj Dosyası).'
              : '${adv.name} ekibi hızlandırdı (Radar -%2, +Ağ %1).',
          declineOutcomeNote:
              '${adv.name}: "Anlaşıldı patron, beklemedeyim."',
          acceptBalanceDelta:
              adv.role == AdvisorRole.legalMole ? -500.0 : 0.0,
          acceptIntelDelta: adv.role == AdvisorRole.legalMole ? 1 : 0,
          acceptRadarDelta:
              adv.role == AdvisorRole.legalMole ? 0.0 : -0.02,
          acceptNetworkDelta:
              adv.role == AdvisorRole.legalMole ? 0.0 : 0.01,
        ),
      );
      advisorCode++;
    }

    return baseContacts;
  }

  /// Mesaj göndericisinin adına göre rehberdeki telefon numarasını döndürür.
  /// Eski kayıtlarla uyumluluk için eski karakter isimleri de desteklenir.
  static String phoneNumberForSender(String senderName) {
    final lower = senderName.toLowerCase();
    if (lower.contains('selin arslan') || lower.contains('victoria')) {
      return '0500 318 44 10';
    }
    if (lower.contains('defne') || lower.contains('ece yılmaz')) {
      return '0500 605 22 87';
    }
    if (lower.contains('maya') || lower.contains('selin aksoy')) {
      return '0500 774 09 15';
    }
    if (lower.contains('aylin')) {
      return '0500 541 28 90';
    }
    if (lower.contains('ece yalçın')) {
      return '0500 882 31 07';
    }
    if (lower.contains('kemal')) return '0500 412 19 04';
    if (lower.contains('serdar')) return '0500 294 61 30';
    if (lower.contains('kuzgun')) return 'Gizli Hat • #01';
    if (lower.contains('operasyon') || lower.contains('#99')) {
      return 'Operasyon Hattı • #99';
    }
    return 'Şifreli Hat • #99';
  }

  /// Mesaj göndericisinin adına göre öncelikli ve yedek avatar yolunu döndürür.
  static ({String? primary, String? fallback}) avatarForSender(
    String senderName,
    String? existingPath,
  ) {
    final lower = senderName.toLowerCase();
    if (lower.contains('selin arslan') || lower.contains('victoria')) {
      return (primary: PhoneAssets.selinArslanAvatar, fallback: existingPath);
    }
    if (lower.contains('defne') || lower.contains('ece yılmaz')) {
      return (primary: PhoneAssets.defneKaracaAvatar, fallback: existingPath);
    }
    if (lower.contains('maya') || lower.contains('selin aksoy')) {
      return (primary: PhoneAssets.mayaDemirAvatar, fallback: existingPath);
    }
    if (lower.contains('aylin')) {
      return (
        primary: PhoneAssets.aylinAvatar,
        fallback: existingPath ?? PhoneAssets.eceYalcinAvatar,
      );
    }
    if (lower.contains('ece yalçın')) {
      return (primary: PhoneAssets.eceYalcinAvatar, fallback: existingPath);
    }
    if (lower.contains('kemal')) {
      return (primary: PhoneAssets.kemalAvatar, fallback: existingPath);
    }
    if (lower.contains('serdar')) {
      return (primary: PhoneAssets.serdarAvatar, fallback: existingPath);
    }
    if (lower.contains('kuzgun')) {
      return (primary: PhoneAssets.kuzgunAvatar, fallback: existingPath);
    }
    if (lower.contains('operasyon') || lower.contains('#99')) {
      return (
        primary: PhoneAssets.operasyonHattiAvatar,
        fallback: existingPath,
      );
    }
    return (
      primary: existingPath ?? PhoneAssets.operasyonHattiAvatar,
      fallback: existingPath != null ? PhoneAssets.operasyonHattiAvatar : null,
    );
  }
}
