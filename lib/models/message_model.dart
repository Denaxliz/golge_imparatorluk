import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../data/character_dialogues_seed.dart';
import '../data/intel_messages_seed.dart';
import '../services/content_pool_service.dart';

/// Gölge Hat şifreli mesaj kategorileri.
enum ShadowMessageCategory {
  marketTip,
  societyInvite,
  rivalThreat,
  intelBrief,
}

extension ShadowMessageCategoryExtension on ShadowMessageCategory {
  String get storageKey {
    switch (this) {
      case ShadowMessageCategory.marketTip:
        return 'market_tip';
      case ShadowMessageCategory.societyInvite:
        return 'society_invite';
      case ShadowMessageCategory.rivalThreat:
        return 'rival_threat';
      case ShadowMessageCategory.intelBrief:
        return 'intel_brief';
    }
  }

  String get labelTr {
    switch (this) {
      case ShadowMessageCategory.marketTip:
        return 'PİYASA TÜYOSU';
      case ShadowMessageCategory.societyInvite:
        return 'CEMİYET';
      case ShadowMessageCategory.rivalThreat:
        return 'TEHDİT';
      case ShadowMessageCategory.intelBrief:
        return 'İSTİHBARAT';
    }
  }

  Color get color {
    switch (this) {
      case ShadowMessageCategory.marketTip:
        return const Color(0xFF4ADE80);
      case ShadowMessageCategory.societyInvite:
        return const Color(0xFFF472B6);
      case ShadowMessageCategory.rivalThreat:
        return const Color(0xFFFF4D4F);
      case ShadowMessageCategory.intelBrief:
        return const Color(0xFF38BDF8);
    }
  }

  IconData get icon {
    switch (this) {
      case ShadowMessageCategory.marketTip:
        return Icons.candlestick_chart_rounded;
      case ShadowMessageCategory.societyInvite:
        return Icons.celebration_rounded;
      case ShadowMessageCategory.rivalThreat:
        return Icons.warning_amber_rounded;
      case ShadowMessageCategory.intelBrief:
        return Icons.lock_outline_rounded;
    }
  }

  static ShadowMessageCategory fromStorageKey(String? key) {
    switch (key) {
      case 'market_tip':
        return ShadowMessageCategory.marketTip;
      case 'society_invite':
        return ShadowMessageCategory.societyInvite;
      case 'rival_threat':
        return ShadowMessageCategory.rivalThreat;
      default:
        return ShadowMessageCategory.intelBrief;
    }
  }
}

/// Şifreli bir mesajın altındaki hızlı yanıt seçeneği.
class MessageQuickReply {
  final String id;
  final String label;
  final String effectHint;
  final String replyFeedback;
  final double balanceDelta;
  final double radarDelta;
  final double networkDelta;
  final String? relationshipId;
  final int relationshipDelta;

  const MessageQuickReply({
    required this.id,
    required this.label,
    required this.effectHint,
    required this.replyFeedback,
    this.balanceDelta = 0.0,
    this.radarDelta = 0.0,
    this.networkDelta = 0.0,
    this.relationshipId,
    this.relationshipDelta = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'effectHint': effectHint,
        'replyFeedback': replyFeedback,
        'balanceDelta': balanceDelta,
        'radarDelta': radarDelta,
        'networkDelta': networkDelta,
        'relationshipId': relationshipId,
        'relationshipDelta': relationshipDelta,
      };

  factory MessageQuickReply.fromJson(Map<String, dynamic> json) {
    return MessageQuickReply(
      id: (json['id'] as String?) ?? 'A',
      label: (json['label'] as String?) ?? 'Yanıtla',
      effectHint: (json['effectHint'] as String?) ?? '',
      replyFeedback: (json['replyFeedback'] as String?) ?? 'Yanıt iletildi.',
      balanceDelta: (json['balanceDelta'] as num?)?.toDouble() ?? 0.0,
      radarDelta: (json['radarDelta'] as num?)?.toDouble() ?? 0.0,
      networkDelta: (json['networkDelta'] as num?)?.toDouble() ?? 0.0,
      relationshipId: json['relationshipId'] as String?,
      relationshipDelta: (json['relationshipDelta'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Gölge Hat şifreli mesaj kutusundaki tek bir mesaj.
class ShadowMessageModel {
  final String id;
  final int week;
  final String senderName;
  final String senderRole;
  final ShadowMessageCategory category;
  final String body;
  final String? avatarImagePath;
  bool isRead;
  final List<MessageQuickReply> quickReplies;
  String? chosenReplyId;
  String? chosenReplyLabel;
  String? chosenReplyEffect;
  String? chosenReplyFeedback;

  ShadowMessageModel({
    required this.id,
    required this.week,
    required this.senderName,
    required this.senderRole,
    required this.category,
    required this.body,
    this.avatarImagePath,
    this.isRead = false,
    this.quickReplies = const [],
    this.chosenReplyId,
    this.chosenReplyLabel,
    this.chosenReplyEffect,
    this.chosenReplyFeedback,
  });

  bool get hasPendingReplies =>
      quickReplies.isNotEmpty && chosenReplyId == null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'week': week,
        'senderName': senderName,
        'senderRole': senderRole,
        'category': category.storageKey,
        'body': body,
        'avatarImagePath': avatarImagePath,
        'isRead': isRead,
        'quickReplies': quickReplies.map((r) => r.toJson()).toList(),
        'chosenReplyId': chosenReplyId,
        'chosenReplyLabel': chosenReplyLabel,
        'chosenReplyEffect': chosenReplyEffect,
        'chosenReplyFeedback': chosenReplyFeedback,
      };

  factory ShadowMessageModel.fromJson(Map<String, dynamic> json) {
    final rawReplies = json['quickReplies'];
    final replies = rawReplies is List
        ? rawReplies
            .whereType<Map<String, dynamic>>()
            .map(MessageQuickReply.fromJson)
            .toList()
        : const <MessageQuickReply>[];

    return ShadowMessageModel(
      id: (json['id'] as String?) ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      week: (json['week'] as num?)?.toInt() ?? 1,
      senderName: (json['senderName'] as String?) ?? 'Bilinmeyen Hat',
      senderRole: (json['senderRole'] as String?) ?? 'Şifreli Kanal',
      category: ShadowMessageCategoryExtension.fromStorageKey(
        json['category'] as String?,
      ),
      body: (json['body'] as String?) ?? '',
      avatarImagePath: json['avatarImagePath'] as String?,
      isRead: (json['isRead'] as bool?) ?? false,
      quickReplies: replies,
      chosenReplyId: json['chosenReplyId'] as String?,
      chosenReplyLabel: json['chosenReplyLabel'] as String?,
      chosenReplyEffect: json['chosenReplyEffect'] as String?,
      chosenReplyFeedback: json['chosenReplyFeedback'] as String?,
    );
  }
}

/// Haftalık geçişlerde ve önemli olaylarda şifreli mesaj üreten yardımcı sınıf.
class ShadowMessageGenerator {
  static List<ShadowMessageModel> createInitialMessages() {
    return [
      ShadowMessageModel(
        id: 'msg_welcome_selin_w1',
        week: 1,
        senderName: 'Selin Arslan',
        senderRole: 'Holding Başkan Yardımcısı',
        category: ShadowMessageCategory.marketTip,
        avatarImagePath: 'assets/images/rel_businesswoman.jpg',
        body:
            'Boğaz\'daki fon masasında adın geçmeye başladı. İlk hamleni doğru yaparsan kapalı ihale kapılarını sana aralayabilirim.',
        isRead: false,
        quickReplies: const [
          MessageQuickReply(
            id: 'A',
            label: 'Ortak piyasa analizine gir',
            effectHint: '+900 TL • +Ağ %2 • Selin +6',
            replyFeedback: 'Selin Arslan hızlı bir finans komisyonu açtı (+900 TL).',
            balanceDelta: 900.0,
            networkDelta: 0.02,
            relationshipId: 'rel_businesswoman',
            relationshipDelta: 6,
          ),
          MessageQuickReply(
            id: 'B',
            label: 'Şimdilik sessiz izle',
            effectHint: 'Radar -%1 • Selin +2',
            replyFeedback: 'Selin soğukkanlı duruşunu beğendi (Radar -%1).',
            radarDelta: -0.01,
            relationshipId: 'rel_businesswoman',
            relationshipDelta: 2,
          ),
        ],
      ),
      ShadowMessageModel(
        id: 'msg_welcome_defne_w1',
        week: 1,
        senderName: 'Defne Karaca',
        senderRole: 'Araştırmacı Gazeteci',
        category: ShadowMessageCategory.intelBrief,
        avatarImagePath: 'assets/images/rel_journalist.jpg',
        body:
            'Gece vardiyasından yazıyorum. Kuzgun Ailesi\'nin liman çevresindeki son hareketlerini yakaladım; haberi önce seninle paylaşayım dedim.',
        isRead: false,
        quickReplies: const [
          MessageQuickReply(
            id: 'A',
            label: 'Kaynak desteğini gönder',
            effectHint: '-250 TL • +Ağ %3 • Defne +6',
            replyFeedback: 'Defne Karaca kulis ağını sana açtı (+Ağ %3).',
            balanceDelta: -250.0,
            networkDelta: 0.03,
            relationshipId: 'rel_journalist',
            relationshipDelta: 6,
          ),
          MessageQuickReply(
            id: 'B',
            label: 'Not aldım, iz bırakma',
            effectHint: 'Radar -%2 • Defne +2',
            replyFeedback: 'İletişim kanalı şifrelendi (Radar -%2).',
            radarDelta: -0.02,
            relationshipId: 'rel_journalist',
            relationshipDelta: 2,
          ),
        ],
      ),
      ShadowMessageModel(
        id: 'msg_welcome_maya_w1',
        week: 1,
        senderName: 'Av. Maya Demir',
        senderRole: 'Kurumsal Avukat',
        category: ShadowMessageCategory.intelBrief,
        avatarImagePath: 'assets/images/rel_lawyer.jpg',
        body:
            'Yeni kurduğun ticari ağda herhangi bir mali inceleme veya soruşturma ihtimaline karşı koruyucu evrakları hazırladım.',
        isRead: false,
        quickReplies: const [
          MessageQuickReply(
            id: 'A',
            label: 'Hukuki kalkanı onayla',
            effectHint: '-300 TL • Radar -%4 • Maya +6',
            replyFeedback: 'Av. Maya Demir dosyalarını güvenceye aldı (Radar -%4).',
            balanceDelta: -300.0,
            radarDelta: -0.04,
            relationshipId: 'rel_lawyer',
            relationshipDelta: 6,
          ),
          MessageQuickReply(
            id: 'B',
            label: 'Yalnızca acil durumda devreye gir',
            effectHint: 'Radar -%1 • Maya +3',
            replyFeedback: 'Maya acil müdahale hattını hazırda tuttu.',
            radarDelta: -0.01,
            relationshipId: 'rel_lawyer',
            relationshipDelta: 3,
          ),
        ],
      ),
      ShadowMessageModel(
        id: 'msg_welcome_ece_w1',
        week: 1,
        senderName: 'Ece Yalçın',
        senderRole: 'Cemiyet & Gala',
        category: ShadowMessageCategory.societyInvite,
        avatarImagePath: 'assets/images/rel_model.jpg',
        body:
            'Boğaz\'daki özel gala listesi bu akşam kapanıyor. Masamda senin için bir yer ayırttım; şehrin elitleriyle tanışmak ister misin?',
        isRead: false,
        quickReplies: const [
          MessageQuickReply(
            id: 'A',
            label: 'VIP davetiyeyi kabul et',
            effectHint: '-350 TL • +Ağ %3 • Ece +8',
            replyFeedback: 'Ece Yalçın seni cemiyetin en güçlü isimleriyle tanıştırdı.',
            balanceDelta: -350.0,
            networkDelta: 0.03,
            relationshipId: 'rel_model',
            relationshipDelta: 8,
          ),
          MessageQuickReply(
            id: 'B',
            label: 'Çiçek gönder, gölgede kal',
            effectHint: '-100 TL • Radar -%2 • Ece +3',
            replyFeedback: 'Zarif jestin Ece\'nin hoşuna gitti, kameralardan uzak kaldın.',
            balanceDelta: -100.0,
            radarDelta: -0.02,
            relationshipId: 'rel_model',
            relationshipDelta: 3,
          ),
        ],
      ),
    ];
  }

  /// Her hafta geçişinde cooldown + shuffle bag havuzuyla (en az 9-10 hafta
  /// tekrarsız) 1 veya 2 kısa şifreli istihbarat/tehdit/tüyo mesajı üretir.
  static List<ShadowMessageModel> generateForWeek({
    required int week,
    required Random random,
    required bool isRivalHostile,
    required bool hasActiveRelationships,
    List<ShadowMessageModel> existingMessages = const [],
    ContentPoolService? contentPool,
  }) {
    // Son 8 mesajın metinlerini tekrarı önlemek için kara listeye al
    final recentBodies =
        existingMessages.take(8).map((m) => m.body.trim()).toSet();

    final rivalTemplates = <ShadowMessageModel Function(String id)>[
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kuzgun Ailesi',
            senderRole: 'Rakip Gölge Oluşum',
            category: ShadowMessageCategory.rivalThreat,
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
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kuzgun Ailesi',
            senderRole: 'Rakip Gölge Oluşum',
            category: ShadowMessageCategory.rivalThreat,
            body:
                'Limandaki adamlarınla fazla içli dışlı olmuşsun. O hatların vergisi bize ödenir.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Küçük bir pay bırak, zaman kazan',
                effectHint: '-250 TL • Radar -%2',
                replyFeedback: 'Kuzgunlar geçici olarak geri çekildi.',
                balanceDelta: -250.0,
                radarDelta: -0.02,
              ),
              MessageQuickReply(
                id: 'B',
                label: '"Kendi hattımı kendim korurum"',
                effectHint: '+Ağ %2 • Radar +%2',
                replyFeedback: 'Liman çevresinde kararlılığın konuşuldu.',
                networkDelta: 0.02,
                radarDelta: 0.02,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kuzgun Ailesi',
            senderRole: 'Rakip Gölge Oluşum',
            category: ShadowMessageCategory.rivalThreat,
            body:
                'Piyasadaki son hamlelerini izliyoruz. Yakında aynı ihalede yüz yüze geleceğiz.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Kulislerde karşı dedikodu yay',
                effectHint: '+Ağ %2 • Radar +%1',
                replyFeedback: 'Rakiplerin ihale ekibinde huzursuzluk çıktı.',
                networkDelta: 0.02,
                radarDelta: 0.01,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Mesajı arşivle, sessiz kal',
                effectHint: 'Radar -%1',
                replyFeedback: 'Sakin kaldın, ekstra şüphe çekmedin.',
                radarDelta: -0.01,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kuzgun Ailesi',
            senderRole: 'Rakip Gölge Oluşum',
            category: ShadowMessageCategory.rivalThreat,
            body:
                'Şehirdeki yükselişin hızlı ama temelsiz. Bir telefonumuzla tüm tedarikçilerin kapıyı kapatır.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Tedarikçilere prim dağıt',
                effectHint: '-300 TL • +Ağ %3',
                replyFeedback: 'Tedarikçiler senin tarafında kalmayı seçti.',
                balanceDelta: -300.0,
                networkDelta: 0.03,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Blöfünü gör ve gülüp geç',
                effectHint: 'Radar -%1 • +Ağ %1',
                replyFeedback: 'Kuzgunların blöfü boşa düştü.',
                radarDelta: -0.01,
                networkDelta: 0.01,
              ),
            ],
          ),
    ];

    final generalTemplates = <ShadowMessageModel Function(String id)>[
      // --- KÖR KEMAL (4 farklı varyasyon) ---
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kör Kemal',
            senderRole: 'Yeraltı Muhbiri',
            category: ShadowMessageCategory.marketTip,
            body:
                'Limanda hareketlilik var, Ham Petrolü takip et. Gece yüklemesinden önce fiyat oynayabilir.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Muhbire bahşiş gönder',
                effectHint: '-150 TL • +Ağ %2',
                replyFeedback: 'Kör Kemal ek kulis bilgisi paylaştı (+Ağ %2).',
                balanceDelta: -150.0,
                networkDelta: 0.02,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Not aldım, sessiz kal',
                effectHint: 'Radar -%1',
                replyFeedback: 'Tüyo kayda alındı, hat kapatıldı (Radar -%1).',
                radarDelta: -0.01,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kör Kemal',
            senderRole: 'Yeraltı Muhbiri',
            category: ShadowMessageCategory.marketTip,
            body:
                'Kapalıçarşı\'da külçe altın el altından toplanıyor; birkaç gün içinde kur sıçrayabilir.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Kuyumcu bağlantısını yokla',
                effectHint: '-120 TL • +Ağ %2',
                replyFeedback: 'Çarşıdaki gizli aracıların seni tanıdı.',
                balanceDelta: -120.0,
                networkDelta: 0.02,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Sessizce izle',
                effectHint: 'Radar -%1',
                replyFeedback: 'İz bırakmadan piyasayı takibe aldın.',
                radarDelta: -0.01,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kör Kemal',
            senderRole: 'Yeraltı / Sokak Gücü',
            category: ShadowMessageCategory.intelBrief,
            body:
                'Arka sokaklarda yeni bir devriye ekibi gezmeye başladı. Bu hafta nakit akışını sakin tut.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Gözcüleri sokağa indir',
                effectHint: '-180 TL • Radar -%3',
                replyFeedback: 'Devriye rotaları önceden bildirildi (Radar -%3).',
                balanceDelta: -180.0,
                radarDelta: -0.03,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Sadece uyarını aldım',
                effectHint: 'Radar -%1',
                replyFeedback: 'Temkinli davrandın (Radar -%1).',
                radarDelta: -0.01,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kör Kemal',
            senderRole: 'Yeraltı / Sokak Gücü',
            category: ShadowMessageCategory.intelBrief,
            body:
                'Eski bir depo kiralayıcısı ucuz malzeme satıyor, aracılık edersen temiz komisyon düşer.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Aracılığı üstlen',
                effectHint: '+320 TL • Radar +%1',
                replyFeedback: 'Hızlı depo aracılığından +320 TL kazandın.',
                balanceDelta: 320.0,
                radarDelta: 0.01,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Bulaşma, iz temiz kalsın',
                effectHint: 'Radar -%1',
                replyFeedback: 'Küçük riski pas geçtin (Radar -%1).',
                radarDelta: -0.01,
              ),
            ],
          ),

      // --- ECE YALÇIN (Cemiyet & Gala • rel_model.jpg) ---
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Ece Yalçın',
            senderRole: 'Cemiyet & Gala',
            category: ShadowMessageCategory.societyInvite,
            avatarImagePath: 'assets/images/rel_model.jpg',
            body:
                'Akşamki Boğaz galasına tek mi geleceksin? Magazin kameraları yine kapıda olacak.',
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
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Ece Yalçın',
            senderRole: 'Cemiyet & Gala',
            category: ShadowMessageCategory.societyInvite,
            avatarImagePath: 'assets/images/rel_model.jpg',
            body:
                'Özel defilenin kulisinde iki ön sıra davetiyem kaldı. Yanımda görünürsen herkes seni konuşur.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Ön sıradan katıl',
                effectHint: '-220 TL • +Ağ %2 • Ece +7',
                replyFeedback: 'Defile kulisinde güçlü isimlerle tanıştın.',
                balanceDelta: -220.0,
                networkDelta: 0.02,
                relationshipId: 'rel_model',
                relationshipDelta: 7,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Çiçek gönder, gelemeyeceğini yaz',
                effectHint: '-100 TL • Ece +3',
                replyFeedback: 'Zarif jestin Ece\'nin hoşuna gitti.',
                balanceDelta: -100.0,
                relationshipId: 'rel_model',
                relationshipDelta: 3,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Ece Yalçın',
            senderRole: 'Cemiyet & Gala',
            category: ShadowMessageCategory.societyInvite,
            avatarImagePath: 'assets/images/rel_model.jpg',
            body:
                'Hafta sonu Bebek\'te kapalı bir teras partisi var. İş dünyasının en zenginleri orada olacak.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Birlikte uğrayalım',
                effectHint: '-280 TL • +Ağ %2 • Ece +6',
                replyFeedback: 'Teras partisinde yeni bağlantılar edindin.',
                balanceDelta: -280.0,
                networkDelta: 0.02,
                relationshipId: 'rel_model',
                relationshipDelta: 6,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Kalabalıktan uzak duralım',
                effectHint: 'Radar -%2',
                replyFeedback: 'Sakin bir akşam seçtin (Radar -%2).',
                radarDelta: -0.02,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Ece Yalçın',
            senderRole: 'Cemiyet & Gala',
            category: ShadowMessageCategory.societyInvite,
            avatarImagePath: 'assets/images/rel_model.jpg',
            body:
                'Bir magazin muhabiri ortak fotoğrafımızı sordu; nasıl yanıt vermemi istersin?',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: '"Sadece iş ve cemiyet dostuyuz" de',
                effectHint: 'Radar -%2 • Ece +4',
                replyFeedback: 'Ece muhabiri ustaca geçiştirdi (Radar -%2).',
                radarDelta: -0.02,
                relationshipId: 'rel_model',
                relationshipDelta: 4,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Gülümse ve gizemli bırak',
                effectHint: '+Ağ %1 • Radar +%1 • Ece +6',
                replyFeedback: 'Cemiyet kulislerinde merak tavan yaptı.',
                networkDelta: 0.01,
                radarDelta: 0.01,
                relationshipId: 'rel_model',
                relationshipDelta: 6,
              ),
            ],
          ),

      // --- DEFNE KARACA (Araştırmacı Gazeteci • rel_journalist.jpg) ---
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Defne Karaca',
            senderRole: 'Araştırmacı Gazeteci',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/rel_journalist.jpg',
            body:
                'Editör masasına mülk devirleriyle ilgili isimsiz bir ihbar geldi. İstersen kaynağını kurcalayayım.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Haberi sümen altı et',
                effectHint: '-250 TL • Radar -%3 • Defne +6',
                replyFeedback: 'Defne ihbarı yayın kurulundan çekti (Radar -%3).',
                balanceDelta: -250.0,
                radarDelta: -0.03,
                relationshipId: 'rel_journalist',
                relationshipDelta: 6,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Bırak konuşsunlar',
                effectHint: '+Ağ %2 • Radar +%1',
                replyFeedback: 'İsmin kulislerde güç gösterisi olarak yankılandı.',
                networkDelta: 0.02,
                radarDelta: 0.01,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Defne Karaca',
            senderRole: 'Araştırmacı Gazeteci',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/rel_journalist.jpg',
            body:
                'Belediye encümeninden sızan bir taslak elime geçti; hangi sektörün denetleneceği yazılı.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Taslağı incele & önlem al',
                effectHint: '-180 TL • Radar -%3 • Defne +5',
                replyFeedback: 'Denetimden önce evraklarını temizledin.',
                balanceDelta: -180.0,
                radarDelta: -0.03,
                relationshipId: 'rel_journalist',
                relationshipDelta: 5,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Teşekkür et, bilgiyi sakla',
                effectHint: '+Ağ %1 • Defne +3',
                replyFeedback: 'Defne bu güveni not etti (+Ağ %1).',
                networkDelta: 0.01,
                relationshipId: 'rel_journalist',
                relationshipDelta: 3,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Defne Karaca',
            senderRole: 'Araştırmacı Gazeteci',
            category: ShadowMessageCategory.marketTip,
            avatarImagePath: 'assets/images/rel_journalist.jpg',
            body:
                'Ekonomi kanalındaki kaynaklarım yarın liman ve tekstil kotalarıyla ilgili açıklama bekliyor.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Kulis haberini paylaşmaya devam et',
                effectHint: '+Ağ %2 • Defne +5',
                replyFeedback: 'Defne yeni piyasa notlarını öncelikli yollayacak.',
                networkDelta: 0.02,
                relationshipId: 'rel_journalist',
                relationshipDelta: 5,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Tüyoyu sessizce değerlendir',
                effectHint: 'Radar -%1',
                replyFeedback: 'İz bırakmadan pozisyon hazırladın.',
                radarDelta: -0.01,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Defne Karaca',
            senderRole: 'Araştırmacı Gazeteci',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/rel_journalist.jpg',
            body:
                'Rakip aileyle ilgili küçük bir skandal haberi hazırlıyorum. İstersen manşete senin açından bakalım.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Haberi destekle',
                effectHint: '-200 TL • +Ağ %3 • Defne +7',
                replyFeedback: 'Basın rüzgârı senin lehine döndü (+Ağ %3).',
                balanceDelta: -200.0,
                networkDelta: 0.03,
                relationshipId: 'rel_journalist',
                relationshipDelta: 7,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Adımı hiç karıştırma',
                effectHint: 'Radar -%2',
                replyFeedback: 'Defne ismini dosyadan tamamen çıkardı.',
                radarDelta: -0.02,
              ),
            ],
          ),

      // --- SELİN ARSLAN (Holding Başkan Yardımcısı • rel_businesswoman.jpg) ---
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Selin Arslan',
            senderRole: 'Holding Başkan Yardımcısı',
            category: ShadowMessageCategory.marketTip,
            avatarImagePath: 'assets/images/rel_businesswoman.jpg',
            body:
                'Kapalıçarşı ve Boğaz fonlarında yeni bir sermaye dalgası başlıyor. Kısa vadeli komisyon paslaşmak ister misin?',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Komisyonu kabul et',
                effectHint: '+950 TL • Radar +%1 • Selin +6',
                replyFeedback: 'Selin Arslan ile hızlı finans aracılığından +950 TL kazandın.',
                balanceDelta: 950.0,
                radarDelta: 0.01,
                relationshipId: 'rel_businesswoman',
                relationshipDelta: 6,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Şimdilik risk alma',
                effectHint: 'Radar -%1',
                replyFeedback: 'Temkinli duruşun kayda geçti (Radar -%1).',
                radarDelta: -0.01,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Selin Arslan',
            senderRole: 'Holding Başkan Yardımcısı',
            category: ShadowMessageCategory.marketTip,
            avatarImagePath: 'assets/images/rel_businesswoman.jpg',
            body:
                'İnşaat ve liman ihalelerinde büyük ortaklık açıldı; sermaye desteği sağlarsan kâr payı hemen yansır.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Konsorsiyuma katıl',
                effectHint: '+1.250 TL • +Ağ %2 • Radar +%2',
                replyFeedback: 'Selin Arslan konsorsiyum kârını hesabına aktardı.',
                balanceDelta: 1250.0,
                networkDelta: 0.02,
                radarDelta: 0.02,
                relationshipId: 'rel_businesswoman',
                relationshipDelta: 6,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Sadece piyasa raporunu al',
                effectHint: '+Ağ %1 • Selin +3',
                replyFeedback: 'Selin gizli piyasa notlarını iletti.',
                networkDelta: 0.01,
                relationshipId: 'rel_businesswoman',
                relationshipDelta: 3,
              ),
            ],
          ),

      // --- AV. MAYA DEMİR (Kurumsal Avukat • rel_lawyer.jpg) ---
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Av. Maya Demir',
            senderRole: 'Kurumsal Avukat',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/rel_lawyer.jpg',
            body:
                'Vergi dairesindeki eski bir sınıf arkadaşım aradı; bu hafta şirket faturaları taranıyor, hemen önlem alalım.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Önleyici hukuk dosyası aç',
                effectHint: '-250 TL • Radar -%4 • Maya +6',
                replyFeedback: 'Av. Maya Demir koruyucu evrakları hazırladı (Radar -%4).',
                balanceDelta: -250.0,
                radarDelta: -0.04,
                relationshipId: 'rel_lawyer',
                relationshipDelta: 6,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Bilgi için teşekkür et',
                effectHint: 'Radar -%1 • Maya +3',
                replyFeedback: 'Maya memnun kaldı (İlgi +3).',
                radarDelta: -0.01,
                relationshipId: 'rel_lawyer',
                relationshipDelta: 3,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Av. Maya Demir',
            senderRole: 'Kurumsal Avukat',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/rel_lawyer.jpg',
            body:
                'Adliye koridorlarında yeni bir savcılık listesi dolaşıyor. Dosyanı erken kapatmak için resmi itiraz sunabilirim.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'İtiraz dilekçesini ver',
                effectHint: '-300 TL • Radar -%5 • Maya +7',
                replyFeedback: 'Av. Maya Demir incelemeyi büyümeden kapattı (Radar -%5).',
                balanceDelta: -300.0,
                radarDelta: -0.05,
                relationshipId: 'rel_lawyer',
                relationshipDelta: 7,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Sessizce takip et',
                effectHint: 'Radar -%1',
                replyFeedback: 'Maya süreci gölgeden izlemeye aldı.',
                radarDelta: -0.01,
              ),
            ],
          ),

      // --- SIZAN İSTİHBARAT & MUHBİR TÜYOLARI ---
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Borsa Muhbiri #09',
            senderRole: 'Şifreli İstihbarat Hattı',
            category: ShadowMessageCategory.marketTip,
            avatarImagePath: 'assets/images/char_kemal.jpg',
            body:
                'Bu hafta Tekstil sektöründe mali denetim var; elindeki tekstil pozisyonlarını gözden geçir, sert dalga gelebilir.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Tüyoyu satın al & pozisyon al',
                effectHint: '-200 TL • +Ağ %2 • Radar -%1',
                replyFeedback: 'Muhbir ekstra sektör raporu iletti (+Ağ %2).',
                balanceDelta: -200.0,
                networkDelta: 0.02,
                radarDelta: -0.01,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Not aldım, piyasayı izle',
                effectHint: 'Radar -%1',
                replyFeedback: 'Piyasa alarmı kuruldu; Tekstil hareketleri takipte.',
                radarDelta: -0.01,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Gümrük Muhbiri',
            senderRole: 'Liman & Lojistik Sızıntısı',
            category: ShadowMessageCategory.marketTip,
            avatarImagePath: 'assets/images/kaptan_murat.jpg',
            body:
                'Limanda konteyner trafiği kilitlendi; bu hafta Lojistik, Liman Hissesi ve Ham Petrol tarafında ani fırsat çıkabilir.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Öncelikli sevkiyat bilgisi iste',
                effectHint: '-300 TL • +Ağ %2',
                replyFeedback: 'Liman tüyosu doğrulandı; Piyasa > Lojistik kartını kontrol et.',
                balanceDelta: -300.0,
                networkDelta: 0.02,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Sadece not et',
                effectHint: 'Ücretsiz',
                replyFeedback: 'İstihbarat arşivine eklendi.',
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Belediye İmar Kaynağı',
            senderRole: 'Gizli Muhbir',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/serdar_ozturk.jpg',
            body:
                'İnşaat ve gayrimenkul fonuna yeni imar onayı sızdı. Piyasada İnşaat sektörüne erken girenler bu hafta kâr yazacak.',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Dosyayı erken al',
                effectHint: '-250 TL • +Ağ %1 • Radar -%1',
                replyFeedback: 'İmar sızıntısı doğrulandı; Piyasa > İnşaat takibe alındı.',
                balanceDelta: -250.0,
                networkDelta: 0.01,
                radarDelta: -0.01,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Mesajı sil',
                effectHint: 'Radar -%1',
                replyFeedback: 'İz bırakmamak için mesaj imha edildi (Radar -%1).',
                radarDelta: -0.01,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Kuzgun Ailesi • Şantaj',
            senderRole: 'Anonim Tehdit Hattı',
            category: ShadowMessageCategory.rivalThreat,
            avatarImagePath: 'assets/images/char_kuzgun.jpg',
            body:
                'ŞANTAJ TEHDİDİ: Depolarından çıkan kayıtsız sevkiyatın fotoğrafları elimizde. Sessiz kalmamız için bedelini öde!',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Sus payı öde & kapat',
                effectHint: '-750 TL • Radar -%3',
                replyFeedback: 'Fotoğraflar imha edildi; şantaj dosyası kapandı (Radar -%3).',
                balanceDelta: -750.0,
                radarDelta: -0.03,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Blöfü gör, geri adım atma',
                effectHint: '+Ağ %2 • Radar +%4',
                replyFeedback: 'Kuzgunlara meydan okudun (+Ağ %2), sokakta gerilim arttı (Radar +%4).',
                networkDelta: 0.02,
                radarDelta: 0.04,
              ),
            ],
          ),
      (id) => ShadowMessageModel(
            id: id,
            week: week,
            senderName: 'Karakol Köstebeği',
            senderRole: 'Emniyet Sızıntısı',
            category: ShadowMessageCategory.intelBrief,
            avatarImagePath: 'assets/images/savci_emre.jpg',
            body:
                'Mali Şube bu hafta Borsa ve yüksek riskli kaçak emtia hesaplarını tarıyor. Radarını %70 üstüne çıkarma!',
            quickReplies: const [
              MessageQuickReply(
                id: 'A',
                label: 'Kayıtları temizle',
                effectHint: '-350 TL • Radar -%4',
                replyFeedback: 'Acil belge temizliği tamamlandı (Radar -%4).',
                balanceDelta: -350.0,
                radarDelta: -0.04,
              ),
              MessageQuickReply(
                id: 'B',
                label: 'Uyarı için teşekkür et',
                effectHint: 'Radar -%1',
                replyFeedback: 'Köstebek nöbette kalmaya devam ediyor.',
                radarDelta: -0.01,
              ),
            ],
          ),
    ];

    // 28 özgün istihbarat şablonu + genişletilmiş Kuzgun (6), Ece (6) ve Operasyon Hattı (#99) havuzu
    final intelSeed = IntelMessagesSeed.allTemplates();
    final kuzgunSeed = CharacterDialoguesSeed.kuzgunMessages();
    final eceSeed = CharacterDialoguesSeed.eceMessages();
    final opsSeed = CharacterDialoguesSeed.opsLineMessages();

    final combinedRivalPool = <IntelMessageTemplate>[
      for (final entry in kuzgunSeed)
        IntelMessageTemplate(
          templateId: entry.id,
          isRivalRelated: true,
          build: entry.build,
        ),
      ...intelSeed.where((t) => t.isRivalRelated),
      for (int i = 0; i < rivalTemplates.length; i++)
        IntelMessageTemplate(
          templateId: 'char_rival_$i',
          isRivalRelated: true,
          build: (id, _) => rivalTemplates[i](id),
        ),
    ];
    final combinedGeneralPool = <IntelMessageTemplate>[
      for (final entry in eceSeed)
        IntelMessageTemplate(
          templateId: entry.id,
          build: entry.build,
        ),
      for (final entry in opsSeed)
        IntelMessageTemplate(
          templateId: entry.id,
          build: entry.build,
        ),
      ...intelSeed.where((t) => !t.isRivalRelated),
      for (int i = 0; i < generalTemplates.length; i++)
        IntelMessageTemplate(
          templateId: 'char_general_$i',
          build: (id, _) => generalTemplates[i](id),
        ),
    ];
    final allCombined = [...combinedGeneralPool, ...combinedRivalPool];
    final usedBodies = <String>{...recentBodies};
    final pickedTemplateIds = <String>{};

    ShadowMessageModel? pickFreshTemplate(
      List<IntelMessageTemplate> pool,
      String suffix,
    ) {
      if (pool.isEmpty) return null;
      if (contentPool != null) {
        final chosen = contentPool.pickFresh(
          pool: pool,
          idOf: (t) => t.templateId,
          currentWeek: week,
          random: random,
          cooldownWeeks: 10,
          extraExcludedIds: pickedTemplateIds,
        );
        if (chosen != null) {
          pickedTemplateIds.add(chosen.templateId);
          final built = chosen.build(
            'msg_w${week}_${suffix}_${chosen.templateId}_${random.nextInt(999)}',
            week,
          );
          usedBodies.add(built.body.trim());
          return built;
        }
      }

      final candidates = <ShadowMessageModel>[];
      for (int i = 0; i < pool.length; i++) {
        final t = pool[i];
        if (pickedTemplateIds.contains(t.templateId)) continue;
        final built = t.build(
          'msg_w${week}_${suffix}_${t.templateId}_${random.nextInt(999)}',
          week,
        );
        if (!usedBodies.contains(built.body.trim())) {
          candidates.add(built);
        }
      }
      if (candidates.isEmpty) return null;
      final picked = candidates[random.nextInt(candidates.length)];
      usedBodies.add(picked.body.trim());
      return picked;
    }

    final result = <ShadowMessageModel>[];
    final firstMsg = isRivalHostile
        ? (pickFreshTemplate(combinedRivalPool, 'a') ??
            pickFreshTemplate(allCombined, 'a'))
        : pickFreshTemplate(allCombined, 'a');
    if (firstMsg != null) {
      result.add(firstMsg);
    }

    // %50 ihtimalle (veya aktif ilişki varsa %60) farklı şablondan ikinci mesaj gelsin
    final secondChance = hasActiveRelationships ? 0.60 : 0.50;
    if (random.nextDouble() < secondChance) {
      final secondMsg = pickFreshTemplate(combinedGeneralPool, 'b');
      if (secondMsg != null) {
        result.add(secondMsg);
      }
    }

    return result;
  }
}
