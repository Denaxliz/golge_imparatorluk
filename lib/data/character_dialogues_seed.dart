import '../models/message_model.dart';

/// Telefon araması için tekrar etmeyen dinamik senaryo modeli.
class PhoneCallScenario {
  final String id;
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

  const PhoneCallScenario({
    required this.id,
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
}

/// Şifreli mesaj şablonu (benzersiz ID ile tekrar önleme havuzu için).
class CharacterMessageEntry {
  final String id;
  final ShadowMessageModel Function(String instanceId, int week) build;

  const CharacterMessageEntry({
    required this.id,
    required this.build,
  });
}

/// Kuzgun Ailesi (mesaj + arama) ve Ece Yalçın (mesaj + arama) için
/// birbirinden bağımsız, çok yönlü diyalog havuzları.
/// Operasyon Hattı (#99) için de özel mesaj şablonu içerir.
class CharacterDialoguesSeed {
  /// Kuzgun Ailesi — 6 farklı şifreli mesaj senaryosu
  /// (tehdit, istihbarat, takas, ortak düşman, ihale paylaşımı, saygı/uyarı).
  static List<CharacterMessageEntry> kuzgunMessages() => [
        CharacterMessageEntry(
          id: 'kuzgun_msg_01_intel',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kuzgun Ailesi',
            senderRole: 'Gizli Hat • İstihbarat',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/char_kuzgun.jpg',
            body:
                'Bugün düşmanlığı kenara bırakalım: Mali Şube yarın sabah hem bizim hem senin liman evraklarını inceleyecek. Hazırlıklı ol.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Dosyaları karşılıklı teyit et',
                effectHint: '-300 TL • Radar -%4 • +Ağ %1',
                replyFeedback:
                    'Kuzgunlarla geçici bilgi akışı sağlandı; denetim riski azaldı (Radar -%4).',
                balanceDelta: -300.0,
                radarDelta: -0.04,
                networkDelta: 0.01,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Bilgiyi not et ama güvenme',
                effectHint: 'Radar -%1',
                replyFeedback:
                    'Kendi kanallarından kontrol ettin; iz bırakmadın (Radar -%1).',
                radarDelta: -0.01,
              ),
            ],
          ),
        ),
        CharacterMessageEntry(
          id: 'kuzgun_msg_02_swap',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kuzgun Ailesi',
            senderRole: 'Arka Kapı Takası',
            category: ShadowMessageCategory.marketTip,
            avatarImagePath: 'assets/images/char_kuzgun.jpg',
            body:
                'Elimizde Avrupa\'dan gelen temiz döviz likiditesi var; istersen piyasa altından küçük bir takas yapalım. İki taraf da kazanır.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Sessiz takasa onay ver',
                effectHint: '+950 TL • Radar +%2',
                replyFeedback:
                    'Kuzgunlarla arka kapı takası tamamlandı (+950 TL, hafif radar izi).',
                balanceDelta: 950.0,
                radarDelta: 0.02,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Reddet: "Sizinle ticaret yapmam"',
                effectHint: '+Ağ %1 • Radar -%1',
                replyFeedback: 'Bağımsız duruşun takdir topladı.',
                networkDelta: 0.01,
                radarDelta: -0.01,
              ),
            ],
          ),
        ),
        CharacterMessageEntry(
          id: 'kuzgun_msg_03_common_enemy',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kuzgun Ailesi',
            senderRole: 'Gizli İttifak Teklifi',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/char_kuzgun.jpg',
            body:
                'Bozkurt Holding dış sermayeyle şehrin tüm ihalelerini toplamaya çalışıyor. İster sev ister sevme, ortak düşmanımız aynı.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Ortak baskı planına katıl',
                effectHint: '-400 TL • +Ağ %4 • Radar +%1',
                replyFeedback:
                    'Bozkurt Holding kulislerde köşeye sıkıştı (+Ağ %4).',
                balanceDelta: -400.0,
                networkDelta: 0.04,
                radarDelta: 0.01,
              ),
              MessageQuickReply(
                id: 'B',
                label: '"Kendi savaşımı kendim veririm"',
                effectHint: '+Ağ %1 • Radar -%1',
                replyFeedback: 'Teklif nazikçe reddedildi; mesafe korundu.',
                networkDelta: 0.01,
                radarDelta: -0.01,
              ),
            ],
          ),
        ),
        CharacterMessageEntry(
          id: 'kuzgun_msg_04_tender_split',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kuzgun Ailesi',
            senderRole: 'İhale Kulisi',
            category: ShadowMessageCategory.marketTip,
            avatarImagePath: 'assets/images/char_kuzgun.jpg',
            body:
                'Gelecek müzayede ve ihalelerde fiyatı şişirmeyelim. Sen kuzey hattını al, biz güney rıhtımında kalalım.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Sözlü centilmenlik anlaşması yap',
                effectHint: '+600 TL Tasarruf • Radar -%2',
                replyFeedback:
                    'Gereksiz fiyat savaşı önlendi (+600 TL, Radar -%2).',
                balanceDelta: 600.0,
                radarDelta: -0.02,
              ),
              MessageQuickReply(
                id: 'B',
                label: '"Tamamı benim olacak"',
                effectHint: '+Ağ %3 • Radar +%2',
                replyFeedback: 'Hırsın yeraltında yankılandı (+Ağ %3).',
                networkDelta: 0.03,
                radarDelta: 0.02,
              ),
            ],
          ),
        ),
        CharacterMessageEntry(
          id: 'kuzgun_msg_05_respect',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kuzgun Ailesi',
            senderRole: 'Özel Not',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/char_kuzgun.jpg',
            body:
                'İtiraf etmeliyiz, son hamlelerin sandığımızdan daha temizdi. Şehirde ciddiye aldığımız sayılı isimlerden biri oldun.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Kısa bir saygı mesajı yolla',
                effectHint: '+Ağ %2 • Radar -%2',
                replyFeedback:
                    'Soğukkanlı üslubun gerilimi düşürdü (Radar -%2, +Ağ %2).',
                networkDelta: 0.02,
                radarDelta: -0.02,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Yanıtsız bırak',
                effectHint: '+Ağ %1',
                replyFeedback: 'Sessizliğin gizemini daha da artırdı (+Ağ %1).',
                networkDelta: 0.01,
              ),
            ],
          ),
        ),
        CharacterMessageEntry(
          id: 'kuzgun_msg_06_turf_warning',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kuzgun Ailesi',
            senderRole: 'Rakip Gölge Oluşum',
            category: ShadowMessageCategory.rivalThreat,
            avatarImagePath: 'assets/images/char_kuzgun.jpg',
            body:
                'Bizim bölgede fazla dikkat çekiyorsun. Sınırını bilmezsen masayı devirmesini biliriz.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Meydan oku: "Yeni patron benim"',
                effectHint: '+Ağ %3 • Radar +%2',
                replyFeedback: 'Sert mesajın yeraltında ses getirdi (+Ağ %3).',
                networkDelta: 0.03,
                radarDelta: 0.02,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Yanıt verme, hattı sil',
                effectHint: 'Radar -%2',
                replyFeedback: 'Soğukkanlı kaldın, iz bırakmadın (Radar -%2).',
                radarDelta: -0.02,
              ),
            ],
          ),
        ),
      ];

  /// Ece Yalçın — 6 farklı şifreli mesaj senaryosu
  /// (gala, sanat, PR, hayır balosu, teras networking, moda haftası).
  static List<CharacterMessageEntry> eceMessages() => [
        CharacterMessageEntry(
          id: 'ece_msg_01_gala',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Ece Yalçın',
            senderRole: 'Cemiyet & Gala',
            category: ShadowMessageCategory.societyInvite,
            avatarImagePath: 'assets/images/rel_model.jpg',
            body:
                'Akşamki Boğaz galasına tek mi geleceksin? Magazin kameraları kapıda olacak ama VIP masamız tamamen izole.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'VIP masa ayırtıyorum',
                effectHint: '-300 TL • Ece +8',
                replyFeedback: 'Ece Yalçın çok sevindi (İlgi +8).',
                balanceDelta: -300.0,
                relationshipId: 'rel_model',
                relationshipDelta: 8,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Bu gece gölgede kalalım',
                effectHint: 'Radar -%2 • Ece -2',
                replyFeedback: 'Kameralardan uzak durdun (Radar -%2).',
                radarDelta: -0.02,
                relationshipId: 'rel_model',
                relationshipDelta: -2,
              ),
            ],
          ),
        ),
        CharacterMessageEntry(
          id: 'ece_msg_02_art',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Ece Yalçın',
            senderRole: 'Sanat & Koleksiyon',
            category: ShadowMessageCategory.societyInvite,
            avatarImagePath: 'assets/images/rel_model.jpg',
            body:
                'Karaköy\'deki çağdaş sanat sergisinin kapalı ön gösterimi var. Büyük koleksiyonerler ve banka yöneticileri orada olacak.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Katalog sponsorluğu al & katıl',
                effectHint: '-380 TL • +Ağ %3 • Ece +7',
                replyFeedback:
                    'Sanat çevresinde elit bir izlenim bıraktın (+Ağ %3, Ece +7).',
                balanceDelta: -380.0,
                networkDelta: 0.03,
                relationshipId: 'rel_model',
                relationshipDelta: 7,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Özel katalog gönderilmesini iste',
                effectHint: '-120 TL • Ece +3',
                replyFeedback: 'Zarif notunla Ece\'nin gönlünü aldın.',
                balanceDelta: -120.0,
                relationshipId: 'rel_model',
                relationshipDelta: 3,
              ),
            ],
          ),
        ),
        CharacterMessageEntry(
          id: 'ece_msg_03_pr',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Ece Yalçın',
            senderRole: 'PR & İmaj Danışmanı',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/rel_model.jpg',
            body:
                'İş dergisinin "Şehrin Sessiz Güçleri" özel dosyasında adın geçiyor. İstersen röportajı tamamen kontrollü PR diline çevireyim.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'PR ekibini devreye sok',
                effectHint: '-320 TL • Radar -%4 • Ece +6',
                replyFeedback:
                    'Kusursuz bir imaj çalışmasıyla şüpheler dağıldı (Radar -%4).',
                balanceDelta: -320.0,
                radarDelta: -0.04,
                relationshipId: 'rel_model',
                relationshipDelta: 6,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Adımı listeden çıkarttır',
                effectHint: 'Radar -%2 • Ece +2',
                replyFeedback: 'Düşük profil korundu (Radar -%2).',
                radarDelta: -0.02,
                relationshipId: 'rel_model',
                relationshipDelta: 2,
              ),
            ],
          ),
        ),
        CharacterMessageEntry(
          id: 'ece_msg_04_charity_ball',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Ece Yalçın',
            senderRole: 'Hayır Balosu',
            category: ShadowMessageCategory.societyInvite,
            avatarImagePath: 'assets/images/rel_model.jpg',
            body:
                'Çocuk eğitim vakfının müzayede gecesine iki özel davetiye ayırdım. İmajını parlatmak için harika bir fırsat.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Müzayedede bağışçı olarak öne çık',
                effectHint: '-450 TL • Radar -%4 • +Ağ %2 • Ece +8',
                replyFeedback:
                    'Vakıf gecesinde ayakta alkışlandın (Radar -%4, +Ağ %2).',
                balanceDelta: -450.0,
                radarDelta: -0.04,
                networkDelta: 0.02,
                relationshipId: 'rel_model',
                relationshipDelta: 8,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Gizli bağış yap, görünme',
                effectHint: '-200 TL • Radar -%2',
                replyFeedback: 'Sessiz bağışın belediye kulislerinde konuşuldu.',
                balanceDelta: -200.0,
                radarDelta: -0.02,
              ),
            ],
          ),
        ),
        CharacterMessageEntry(
          id: 'ece_msg_05_fashion',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Ece Yalçın',
            senderRole: 'Moda Haftası',
            category: ShadowMessageCategory.societyInvite,
            avatarImagePath: 'assets/images/rel_model.jpg',
            body:
                'Uluslararası moda haftasının kulisinde yabancı yatırımcılar var. Birlikte uğrarsak tekstil ve lüks bağlantıları açılır.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Kulis geçişiyle katıl',
                effectHint: '-260 TL • +Ağ %3 • Ece +7',
                replyFeedback:
                    'Moda kulisinde güçlü tekstil ve medya bağlantıları kuruldu.',
                balanceDelta: -260.0,
                networkDelta: 0.03,
                relationshipId: 'rel_model',
                relationshipDelta: 7,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Bu hafta işler yoğun, ertele',
                effectHint: 'Radar -%1 • Ece -1',
                replyFeedback: 'Ece anlayışla karşıladı.',
                radarDelta: -0.01,
                relationshipId: 'rel_model',
                relationshipDelta: -1,
              ),
            ],
          ),
        ),
        CharacterMessageEntry(
          id: 'ece_msg_06_terrace_rumor',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Ece Yalçın',
            senderRole: 'Cemiyet & Kulis',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/rel_model.jpg',
            body:
                'Dün geceki teras davetinde Bozkurt Holding yöneticileri bir belediye ihalesini konuşuyordu. İsimleri not ettim.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Notları ödüllendirip al',
                effectHint: '-250 TL • +Ağ %3 • Ece +6',
                replyFeedback:
                    'Ece\'nin cemiyet kulağı yine iş başında (+Ağ %3, Ece +6).',
                balanceDelta: -250.0,
                networkDelta: 0.03,
                relationshipId: 'rel_model',
                relationshipDelta: 6,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Bilgi için teşekkür et',
                effectHint: 'Ece +3',
                replyFeedback: 'Ece mutlu oldu (İlgi +3).',
                relationshipId: 'rel_model',
                relationshipDelta: 3,
              ),
            ],
          ),
        ),
      ];

  /// Operasyon Hattı (#99) için özel şifreli mesaj şablonu.
  static List<CharacterMessageEntry> opsLineMessages() => [
        CharacterMessageEntry(
          id: 'ops_line_99_brief',
          build: (id, week) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Operasyon Hattı',
            senderRole: 'Şifreli Koordinasyon • #99',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/operasyon_hatti.png',
            body:
                'Saha ekipleri raporladı: Bölgedeki gözcü rotaları güncellendi. Bu hafta kritik hamle öncesi şifreli protokolü açabiliriz.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Sessiz protokolü onayla',
                effectHint: '-250 TL • Radar -%3 • +Ağ %1',
                replyFeedback:
                    'Operasyon Hattı #99 saha izlerini temizledi (Radar -%3).',
                balanceDelta: -250.0,
                radarDelta: -0.03,
                networkDelta: 0.01,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Sadece izleme modunda kal',
                effectHint: 'Radar -%1',
                replyFeedback: 'Ekipler pasif nöbette bekliyor (Radar -%1).',
                radarDelta: -0.01,
              ),
            ],
          ),
        ),
      ];

  /// Kuzgun Ailesi — 6 farklı telefon araması senaryosu.
  static const List<PhoneCallScenario> kuzgunCallScenarios = [
    PhoneCallScenario(
      id: 'kuzgun_call_01_intel',
      incomingReason: 'Acil İstihbarat Paylaşımı',
      callDialogue:
          '"Şaşıracaksın ama sana iyilik yapıyoruz: Savcılıktaki ortak bir kaynak, yarınki tarama listesini sızdırdı. Defterlerini bu gece topla."',
      acceptButtonLabel: 'İstihbaratı Doğrula',
      acceptEffectSummary: '-300 TL • Radar -%4 • +Ağ %1',
      acceptOutcomeNote:
          'Kuzgun sızıntısı doğrulandı; acil evrak temizliği yapıldı (Radar -%4).',
      declineOutcomeNote:
          'Kuzgun hattı kapattı: "Uyarmadı deme..."',
      acceptBalanceDelta: -300.0,
      acceptRadarDelta: -0.04,
      acceptNetworkDelta: 0.01,
    ),
    PhoneCallScenario(
      id: 'kuzgun_call_02_swap',
      incomingReason: 'Gizli Takas Teklifi',
      callDialogue:
          '"Elimizde bir bürokratın eski ajandası var, bizde işe yaramıyor. Küçük bir bedel ödersen dosyayı doğrudan kuryeyle yollayalım."',
      acceptButtonLabel: 'Dosya Takasını Yap',
      acceptEffectSummary: '-900 TL • +1 Şantaj • +Ağ %2',
      acceptOutcomeNote:
          'Kuzgunlarla gizli takas tamamlandı (+1 Şantaj Dosyası, +Ağ %2).',
      declineOutcomeNote:
          'Takası reddettin; dosya başka bir alıcıya gitti.',
      acceptBalanceDelta: -900.0,
      acceptIntelDelta: 1,
      acceptNetworkDelta: 0.02,
    ),
    PhoneCallScenario(
      id: 'kuzgun_call_03_common_enemy',
      incomingReason: 'Ortak Düşman Pazarlığı',
      callDialogue:
          '"Bozkurt Holding dışarıdan sıcak parayla limanı yutmak üzere. Bu hafta omuz verirsen rıhtım gelirinden sana da pay bırakırız."',
      acceptButtonLabel: 'Kısa İttifaka Gir',
      acceptEffectSummary: '+1.100 TL • +Ağ %2 • Radar +%2',
      acceptOutcomeNote:
          'Bozkurt Holding geri adım attı; ortak operasyondan +1.100 TL geldi.',
      declineOutcomeNote:
          'Tarafsız kaldın; Kuzgunlar masayı tek başına kurdu (Radar -%1).',
      acceptBalanceDelta: 1100.0,
      acceptNetworkDelta: 0.02,
      acceptRadarDelta: 0.02,
      declineRadarDelta: -0.01,
    ),
    PhoneCallScenario(
      id: 'kuzgun_call_04_parley',
      incomingReason: 'Ateşkes & Bölge Paylaşımı',
      callDialogue:
          '"Sürekli birbirimizi yıpratmak sadece emniyetin işine yarıyor. Şu an sakinleşip piyasa payını paylaşmaya ne dersin?"',
      acceptButtonLabel: 'Masaya Otur',
      acceptEffectSummary: 'Radar -%3 • +Ağ %2',
      acceptOutcomeNote:
          'Soğuk barış sağlandı; sokaklardaki baskı azaldı (Radar -%3, +Ağ %2).',
      declineOutcomeNote:
          'Barış teklifini reddettin; gerilim yüksek seyrediyor.',
      acceptRadarDelta: -0.03,
      acceptNetworkDelta: 0.02,
    ),
    PhoneCallScenario(
      id: 'kuzgun_call_05_liquidation',
      incomingReason: 'Acil Nakit & Emtia Fırsatı',
      callDialogue:
          '"Limanda bir konteyner acilen elden çıkacak. Piyasa fiyatının altında kapatmak istersen yarım saatin var."',
      acceptButtonLabel: 'Fırsatı Kapat',
      acceptEffectSummary: '+850 TL • Radar +%2',
      acceptOutcomeNote:
          'Kuzgunların acil satışı kasana +850 TL net kâr yazdı (Radar +%2).',
      declineOutcomeNote:
          'Temkinli kalıp riskten uzak durdun (Radar -%1).',
      acceptBalanceDelta: 850.0,
      acceptRadarDelta: 0.02,
      declineRadarDelta: -0.01,
    ),
    PhoneCallScenario(
      id: 'kuzgun_call_06_threat',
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

  /// Ece Yalçın — 6 farklı telefon araması senaryosu.
  static const List<PhoneCallScenario> eceCallScenarios = [
    PhoneCallScenario(
      id: 'ece_call_01_gala',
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
    PhoneCallScenario(
      id: 'ece_call_02_art',
      incomingReason: 'Özel Sanat Galerisi Açılışı',
      callDialogue:
          '"Galataport\'ta sadece 30 seçkin konuğun çağrıldığı özel bir resim açılışı var. Koleksiyonerlerle masaya oturmak ister misin?"',
      acceptButtonLabel: 'Ön Gösterime Katıl',
      acceptEffectSummary: '-350 TL • +Ağ %3 • Ece +7',
      acceptOutcomeNote:
          'Sanat çevresinde elit dostluklar kurdun (+Ağ %3, Ece +7).',
      declineOutcomeNote:
          'Ece: "Canın sağ olsun, sergi kataloğunu sana yollarım."',
      acceptBalanceDelta: -350.0,
      acceptNetworkDelta: 0.03,
      relationshipId: 'rel_model',
      acceptRelationshipDelta: 7,
    ),
    PhoneCallScenario(
      id: 'ece_call_03_pr_shield',
      incomingReason: 'Acil PR & Magazin Kontrolü',
      callDialogue:
          '"Bir magazin sitesi senin hakkında dedikodu haberi girmek üzereydi. Hemen devreye girip haberi olumlu hayırseverlik haberine çevirebilirim!"',
      acceptButtonLabel: 'PR Müdahalesini Başlat',
      acceptEffectSummary: '-400 TL • Radar -%4 • Ece +8',
      acceptOutcomeNote:
          'Ece haberi tamamen lehine çevirdi: Radar -%4 ve İlgi +8.',
      declineOutcomeNote:
          'Kendi haline bıraktın; Ece küçük bir sitem etti.',
      acceptBalanceDelta: -400.0,
      acceptRadarDelta: -0.04,
      relationshipId: 'rel_model',
      acceptRelationshipDelta: 8,
    ),
    PhoneCallScenario(
      id: 'ece_call_04_charity',
      incomingReason: 'Hayır Müzayedesi Çağrısı',
      callDialogue:
          '"Vakfın burs gecesinde sahneye çıkacak büyük bir bağışçı arıyorlar. Hem belediye hem basın bu hamleyi uzun süre unutmaz."',
      acceptButtonLabel: 'Gecenin Sponsoru Ol',
      acceptEffectSummary: '-550 TL • Radar -%4 • +Ağ %2 • Ece +9',
      acceptOutcomeNote:
          'Burs gecesinde büyük prestij kazandın (Radar -%4, +Ağ %2, Ece +9).',
      declineOutcomeNote:
          'Bütçeni korudun; Ece geceden fotoğraf göndereceğini söyledi.',
      acceptBalanceDelta: -550.0,
      acceptRadarDelta: -0.04,
      acceptNetworkDelta: 0.02,
      relationshipId: 'rel_model',
      acceptRelationshipDelta: 9,
    ),
    PhoneCallScenario(
      id: 'ece_call_05_fashion',
      incomingReason: 'Moda Haftası VIP Kulis',
      callDialogue:
          '"Uluslararası moda haftasında İtalyan tasarımcılar ve tekstil baronları aynı locada. Sadece bir saat uğramamız yeterli."',
      acceptButtonLabel: 'Locaya Uğra',
      acceptEffectSummary: '-300 TL • +Ağ %2 • Ece +6',
      acceptOutcomeNote:
          'Moda locasında yeni ticari kapılar açıldı (+Ağ %2, Ece +6).',
      declineOutcomeNote:
          'Yoğun olduğunu belirttin; radar temiz kaldı (Radar -%1).',
      acceptBalanceDelta: -300.0,
      acceptNetworkDelta: 0.02,
      relationshipId: 'rel_model',
      acceptRelationshipDelta: 6,
      declineRadarDelta: -0.01,
    ),
    PhoneCallScenario(
      id: 'ece_call_06_secret_intro',
      incomingReason: 'Üst Düzey Finans Tanışması',
      callDialogue:
          '"Boğaz\'daki gizli bir yemek sonrası yabancı bir fon yöneticisi seni sordu. İstersen yarın kahve için resmi bir tanışma ayarlayayım."',
      acceptButtonLabel: 'Tanışmayı Ayarla',
      acceptEffectSummary: '+750 TL Komisyon • +Ağ %2 • Ece +6',
      acceptOutcomeNote:
          'Yabancı fon görüşmesi harika geçti (+750 TL, +Ağ %2).',
      declineOutcomeNote:
          'Ece görüşmeyi başka haftaya erteledi.',
      acceptBalanceDelta: 750.0,
      acceptNetworkDelta: 0.02,
      relationshipId: 'rel_model',
      acceptRelationshipDelta: 6,
    ),
  ];

  /// İlgili kişi ID'si için çoklu arama senaryosu havuzunu döndürür.
  static List<PhoneCallScenario> callScenariosForContact(String contactId) {
    switch (contactId) {
      case 'kuzgun':
        return kuzgunCallScenarios;
      case 'ece_yalcin':
        return eceCallScenarios;
      default:
        return const [];
    }
  }
}
