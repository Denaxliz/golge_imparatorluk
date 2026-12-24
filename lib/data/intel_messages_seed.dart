import '../models/message_model.dart';

/// Tekrar önleyici `ContentPoolService` için sabit şablon kimliği taşıyan
/// şifreli telefon / istihbarat mesajı tanımı.
class IntelMessageTemplate {
  final String templateId;
  final bool isRivalRelated;
  final ShadowMessageModel Function(String instanceId, int week) build;

  const IntelMessageTemplate({
    required this.templateId,
    this.isRivalRelated = false,
    required this.build,
  });
}

/// 28 adet özgün şifreli istihbarat mesajı, borsa/liman/tekstil/inşaat/belediye
/// tüyosu, rakip tehdidi ve sokak söylentisi havuzu.
class IntelMessagesSeed {
  static List<IntelMessageTemplate> allTemplates() {
    return [
      // --- BORSA, DÖVİZ, ALTIN & GÖLGE COİN (6) ---
      IntelMessageTemplate(
        templateId: 'intel_01_textile_audit',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Borsa Muhbiri #09',
          senderRole: 'Şifreli Piyasa Hattı',
          category: ShadowMessageCategory.marketTip,
          avatarImagePath: 'assets/images/char_kemal.jpg',
          body:
              'Bu hafta Tekstil sektöründe mali denetim var; Tekstil Emtia pozisyonlarını gözden geçir, sert düşüş gelebilir.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Detaylı denetim listesini al',
              effectHint: '-200 TL • +Ağ %2 • Radar -%1',
              replyFeedback: 'Denetim raporu geldi; Tekstil kartını takip et (+Ağ %2).',
              balanceDelta: -200.0,
              networkDelta: 0.02,
              radarDelta: -0.01,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Not aldım, takipteyim',
              effectHint: 'Radar -%1',
              replyFeedback: 'Piyasa alarmı kuruldu (Radar -%1).',
              radarDelta: -0.01,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_02_crypto_whale',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Anonim Balina',
          senderRole: 'Gölge Coin Ağı',
          category: ShadowMessageCategory.marketTip,
          avatarImagePath: 'assets/images/asset_crypto_mining.jpg',
          body:
              'Gölge Coin cüzdanlarında gece yarısı dev transfer görüldü; bu hafta kripto tahtası sert sallanacak.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Cüzdan adresini takip ettir',
              effectHint: '-300 TL • +Ağ %2',
              replyFeedback: 'Balina hareketi çözüldü (+Ağ %2).',
              balanceDelta: -300.0,
              networkDelta: 0.02,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Uzak dur, güvenli kal',
              effectHint: 'Radar -%1',
              replyFeedback: 'Riskli tahtadan uzak durdun (Radar -%1).',
              radarDelta: -0.01,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_03_gold_vault',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Kapalıçarşı Sarrafı',
          senderRole: 'Değerli Maden Hattı',
          category: ShadowMessageCategory.marketTip,
          avatarImagePath: 'assets/images/asset_gold_bullion.jpg',
          body:
              'Kapalıçarşı\'da fiziki Külçe Altın talebi patladı. Büyük aileler nakdi altına çeviriyor.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Öncelikli külçe rezerve et',
              effectHint: '-250 TL • +Ağ %1',
              replyFeedback: 'Sarraf sana özel makas açtı (+Ağ %1).',
              balanceDelta: -250.0,
              networkDelta: 0.01,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Teşekkür et, kapat',
              effectHint: 'Ücretsiz',
              replyFeedback: 'Tüyo not edildi.',
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_04_forex_cb',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Banka Kulisi #14',
          senderRole: 'Döviz Masası',
          category: ShadowMessageCategory.marketTip,
          avatarImagePath: 'assets/images/serdar_ozturk.jpg',
          body:
              'Merkez kulisinden sızan not: Dolar ve Euro makasında hafta sonu yeni hareket bekleniyor.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Arbitraj komisyonu öde',
              effectHint: '+550 TL • Radar +%1',
              replyFeedback: 'Kısa vadeli döviz arbitrajından +550 TL geldi.',
              balanceDelta: 550.0,
              radarDelta: 0.01,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Sadece raporu sakla',
              effectHint: 'Radar -%1',
              replyFeedback: 'Temkinli duruşun iz bırakmadı (Radar -%1).',
              radarDelta: -0.01,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_05_kuzgun_stock',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Borsa Muhbiri #09',
          senderRole: 'Hisse Sızıntısı',
          category: ShadowMessageCategory.marketTip,
          avatarImagePath: 'assets/images/asset_kuzgun_holding.jpg',
          body:
              'Kuzgun Holding hisselerinde blok satış söylentisi dolaşıyor. Tahtada ani düşüş gelirse ucuza toplanabilir.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Söylentiyi yay (Karşı Algı)',
              effectHint: '-350 TL • +Ağ %2 • Radar +%2',
              replyFeedback: 'Kuzgun Holding tahtasında panik yarattın (+Ağ %2).',
              balanceDelta: -350.0,
              networkDelta: 0.02,
              radarDelta: 0.02,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Sessizce tahtayı izle',
              effectHint: '+Ağ %1',
              replyFeedback: 'Borsa ekranında fırsat kolluyorsun (+Ağ %1).',
              networkDelta: 0.01,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_06_blackmarket_drop',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Kör Kemal',
          senderRole: 'Yeraltı Aracısı',
          category: ShadowMessageCategory.marketTip,
          avatarImagePath: 'assets/images/char_kemal.jpg',
          body:
              'Kara borsada kaçak lüks emtia arzı azaldı; elinde mal tutanlar bu hafta yüksek marjla çıkabilir.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Alıcı listesini iste',
              effectHint: '-200 TL • +Ağ %2 • Radar +%1',
              replyFeedback: 'Kemal VIP alıcı listesini yolladı (+Ağ %2).',
              balanceDelta: -200.0,
              networkDelta: 0.02,
              radarDelta: 0.01,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Bu hafta temiz kal',
              effectHint: 'Radar -%2',
              replyFeedback: 'Kaçak piyasadan uzak durdun (Radar -%2).',
              radarDelta: -0.02,
            ),
          ],
        ),
      ),

      // --- LİMAN, LOJİSTİK & PETROL (5) ---
      IntelMessageTemplate(
        templateId: 'intel_07_port_strike',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Gümrük Muhbiri',
          senderRole: 'Liman & Lojistik',
          category: ShadowMessageCategory.marketTip,
          avatarImagePath: 'assets/images/kaptan_murat.jpg',
          body:
              'Ambarlı rıhtımında konteyner yoğunluğu zirvede; Liman Hissesi ve Ham Petrol bu hafta hareketli olacak.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Öncelikli yükleme hakkı al',
              effectHint: '-300 TL • +Ağ %2',
              replyFeedback: 'Liman tüyosu doğrulandı (+Ağ %2).',
              balanceDelta: -300.0,
              networkDelta: 0.02,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Not et, devam et',
              effectHint: 'Ücretsiz',
              replyFeedback: 'Lojistik notu arşivlendi.',
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_08_oil_tanker',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Boğaz Kılavuzu',
          senderRole: 'Deniz Trafik Hattı',
          category: ShadowMessageCategory.marketTip,
          avatarImagePath: 'assets/images/asset_crude_oil.jpg',
          body:
              'Boğaz geçişinde iki dev yakıt tankeri beklemeye alındı; Ham Petrol fiyatlarında sert sıçrama ihtimali var.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Depolama komisyonu kes',
              effectHint: '+650 TL • Radar +%2',
              replyFeedback: 'Acil yakıt aracılığından +650 TL kazandın.',
              balanceDelta: 650.0,
              radarDelta: 0.02,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Sadece borsada değerlendir',
              effectHint: 'Radar -%1',
              replyFeedback: 'Sessizce piyasa ekranına yöneldin (Radar -%1).',
              radarDelta: -0.01,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_09_customs_shift',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Kaptan Murat Hattı',
          senderRole: 'Gece Vardiyası',
          category: ShadowMessageCategory.intelBrief,
          avatarImagePath: 'assets/images/kaptan_murat.jpg',
          body:
              'Gümrük gece vardiyası değişti; eski memurlar merkeze çekildi. Lojistik sevkiyatlarında ekstra dikkat gerekiyor.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Yeni vardiya ile tanış',
              effectHint: '-400 TL • +Ağ %2 • Radar -%2',
              replyFeedback: 'Yeni vardiya amiriyle bağ kuruldu (Radar -%2).',
              balanceDelta: -400.0,
              networkDelta: 0.02,
              radarDelta: -0.02,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Sevkiyatı yavaşlat',
              effectHint: 'Radar -%2',
              replyFeedback: 'Sevkiyatlar düşük profilde tutuldu (Radar -%2).',
              radarDelta: -0.02,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_10_logistics_route',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Tır Filosu Şefi',
          senderRole: 'Anadolu Hattı',
          category: ShadowMessageCategory.intelBrief,
          avatarImagePath: 'assets/images/card_piyasa_lojistik.jpg',
          body:
              'Otoyol kantarlarında bu hafta sürpriz denetim var; kayıt dışı araçları yan yollara çekelim mi?',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Alternatif rotaya geçir',
              effectHint: '-200 TL • Radar -%3',
              replyFeedback: 'Konvoy temiz rotadan geçti (Radar -%3).',
              balanceDelta: -200.0,
              radarDelta: -0.03,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Normal devam et',
              effectHint: '+350 TL • Radar +%2',
              replyFeedback: 'Hızlı teslimat kâr getirdi (+350 TL), dikkat çekti.',
              balanceDelta: 350.0,
              radarDelta: 0.02,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_11_port_tender',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Liman İşletme Kaynağı',
          senderRole: 'İhale Kulisi',
          category: ShadowMessageCategory.marketTip,
          avatarImagePath: 'assets/images/asset_port.jpg',
          body:
              'Yeni konteyner vinci yatırımı onaylandı; Liman Hissesi uzun vadede prim yapmaya hazırlanıyor.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Teknik raporu satın al',
              effectHint: '-250 TL • +Ağ %2',
              replyFeedback: 'Liman fizibilite raporu arşivlendi (+Ağ %2).',
              balanceDelta: -250.0,
              networkDelta: 0.02,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Bilgi için sağ ol',
              effectHint: 'Ücretsiz',
              replyFeedback: 'Kaynak takipte kalmaya devam ediyor.',
            ),
          ],
        ),
      ),

      // --- TEKSTİL SEKTÖRÜ (5) ---
      IntelMessageTemplate(
        templateId: 'intel_12_textile_export',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Merter Atölye Kaynağı',
          senderRole: 'Tekstil İhracat',
          category: ShadowMessageCategory.marketTip,
          avatarImagePath: 'assets/images/card_piyasa_tekstil.jpg',
          body:
              'Avrupa\'dan büyük sezon siparişi düştü; Merter ve Osmanbey\'de Tekstil Emtia fiyatları kıpırdanıyor.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Fason komisyonu bağla',
              effectHint: '+500 TL • +Ağ %1 • Radar +%1',
              replyFeedback: 'İhracat komisyonundan +500 TL kasanıza aktı.',
              balanceDelta: 500.0,
              networkDelta: 0.01,
              radarDelta: 0.01,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Sadece borsadan izle',
              effectHint: 'Radar -%1',
              replyFeedback: 'Tekstil tüyosu not alındı.',
              radarDelta: -0.01,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_13_textile_warehouse',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Zeytinburnu Depocu',
          senderRole: 'Sokak Söylentisi',
          category: ShadowMessageCategory.intelBrief,
          avatarImagePath: 'assets/images/asset_textile.jpg',
          body:
              'Rakip bir tekstil deposunda vergi müfettişleri baskın yaptı; piyasada ucuz kumaş balyaları el altından satılıyor.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Ucuza kapat & çevir',
              effectHint: '+700 TL • Radar +%3',
              replyFeedback: 'Hızlı al-sattan +700 TL çıktı, hafif iz bıraktı.',
              balanceDelta: 700.0,
              radarDelta: 0.03,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Bulaşma, iz bırakma',
              effectHint: 'Radar -%2',
              replyFeedback: 'Temiz kaldın (Radar -%2).',
              radarDelta: -0.02,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_14_textile_customs',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Tekstil Sendikası',
          senderRole: 'Sektör Sızıntısı',
          category: ShadowMessageCategory.marketTip,
          avatarImagePath: 'assets/images/card_piyasa_tekstil.jpg',
          body:
              'İthal iplik vergisi gündemde; yerli tekstil emtiası bu hafta beklenmedik dalgalanma gösterebilir.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Lobi masasına destek ver',
              effectHint: '-300 TL • +Ağ %2',
              replyFeedback: 'Tekstil lobisi seni listeye aldı (+Ağ %2).',
              balanceDelta: -300.0,
              networkDelta: 0.02,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Gelişmeleri izle',
              effectHint: 'Ücretsiz',
              replyFeedback: 'Sektör notu kaydedildi.',
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_15_textile_counterfeit',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Kayıt Dışı Toptancı',
          senderRole: 'Arka Sokak Teklifi',
          category: ShadowMessageCategory.intelBrief,
          avatarImagePath: 'assets/images/char_kemal.jpg',
          body:
              'Etiketsiz lüks tekstil serisi hazır. Dağıtıma ortak olursan tek seferde nakit bırakır ama maliye gözü açık.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Dağıtıma ortak ol',
              effectHint: '+950 TL • Radar +%4',
              replyFeedback: 'Kayıt dışı dağıtım +950 TL bıraktı (Radar +%4).',
              balanceDelta: 950.0,
              radarDelta: 0.04,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Reddet',
              effectHint: 'Radar -%2',
              replyFeedback: 'Riskli teklifi geri çevirdin (Radar -%2).',
              radarDelta: -0.02,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_16_textile_buyer',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Defne Karaca',
          senderRole: 'Araştırmacı Gazeteci',
          category: ShadowMessageCategory.intelBrief,
          avatarImagePath: 'assets/images/rel_journalist.jpg',
          body:
              'Büyük bir tekstil zinciri iflas erteleme istiyor. Haberi yarın basmadan önce sana fısıldıyorum.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Özel bilgi teşekkürü yolla',
              effectHint: '-200 TL • +Ağ %2 • Defne +5',
              replyFeedback: 'Defne Karaca ile bağın güçlendi (+Ağ %2).',
              balanceDelta: -200.0,
              networkDelta: 0.02,
              relationshipId: 'rel_journalist',
              relationshipDelta: 5,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Teşekkür et',
              effectHint: 'Defne +2',
              replyFeedback: 'Defne memnun kaldı.',
              relationshipId: 'rel_journalist',
              relationshipDelta: 2,
            ),
          ],
        ),
      ),

      // --- İNŞAAT & BELEDİYE İMAR (5) ---
      IntelMessageTemplate(
        templateId: 'intel_17_zoning_leak',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Belediye İmar Kaynağı',
          senderRole: 'Meclis Sızıntısı',
          category: ShadowMessageCategory.intelBrief,
          avatarImagePath: 'assets/images/card_piyasa_insaat.jpg',
          body:
              'Yeni kentsel dönüşüm imar planı komisyondan geçti! İnşaat Fonu bu hafta yatırımcıların gözdesi olabilir.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Ada/parsel listesini al',
              effectHint: '-350 TL • +Ağ %2 • Radar -%1',
              replyFeedback: 'İmar dosyası elinde; Piyasa > İnşaat takipte (+Ağ %2).',
              balanceDelta: -350.0,
              networkDelta: 0.02,
              radarDelta: -0.01,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Mesajı sil, iz bırakma',
              effectHint: 'Radar -%1',
              replyFeedback: 'Mesaj şifreli biçimde imha edildi.',
              radarDelta: -0.01,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_18_muni_permit',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Belediye Kalem Müdürü',
          senderRole: 'Yerel Yönetim Hattı',
          category: ShadowMessageCategory.intelBrief,
          avatarImagePath: 'assets/images/card_siyaset_belediye.jpg',
          body:
              'İlçe belediyesinde ruhsat harçları güncelleniyor. Erken bağış yapan iş insanları öncelikli sıraya alındı.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Kültür fonuna bağış yap',
              effectHint: '-400 TL • +Ağ %2 • Radar -%2',
              replyFeedback: 'Belediye nezdinde itibarın arttı (Radar -%2).',
              balanceDelta: -400.0,
              networkDelta: 0.02,
              radarDelta: -0.02,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Sıranı bekle',
              effectHint: 'Ücretsiz',
              replyFeedback: 'Normal prosedürden devam edildi.',
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_19_construction_cement',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Müteahhitler Kulübü',
          senderRole: 'İnşaat Kulisi',
          category: ShadowMessageCategory.marketTip,
          avatarImagePath: 'assets/images/asset_construction_fund.jpg',
          body:
              'Çimento ve demir tedarikinde darboğaz çıktı; büyük şantiyeler nakit sıkışıklığında. Fon tarafında fırsat doğabilir.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Kısa vadeli malzeme kredisi ver',
              effectHint: '+750 TL • Radar +%1',
              replyFeedback: 'Müteahhitlerden yüksek komisyon alındı (+750 TL).',
              balanceDelta: 750.0,
              radarDelta: 0.01,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Sadece piyasayı izle',
              effectHint: '+Ağ %1',
              replyFeedback: 'İnşaat sektörü radarında (+Ağ %1).',
              networkDelta: 0.01,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_20_muni_election_whisper',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Siyaset Danışmanı',
          senderRole: 'Seçim Kulisi',
          category: ShadowMessageCategory.intelBrief,
          avatarImagePath: 'assets/images/golge_secim_fonu.jpg',
          body:
              'Anketler başa baş gidiyor! Siyaset Masası\'nda son hamleyi yapan taraf gelecek 8 haftanın ihale kurallarını yazacak.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Anket verilerini satın al',
              effectHint: '-300 TL • +Ağ %2',
              replyFeedback: 'Gizli sandık anketi masana ulaştı (+Ağ %2).',
              balanceDelta: -300.0,
              networkDelta: 0.02,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Not aldım',
              effectHint: 'Ücretsiz',
              replyFeedback: 'Siyaset Masası zamanı geldiğinde hazırsın.',
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_21_foundation_praise',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Mahalle Muhtarı',
          senderRole: 'Sokak Nabzı',
          category: ShadowMessageCategory.societyInvite,
          avatarImagePath: 'assets/images/hayirseverlik_vakif.jpg',
          body:
              'Mahallede hayırsever iş insanlarının adı dilden dile dolaşıyor. Vakıf ve burs destekleri zabıtanın tavrını yumuşatıyor.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Mahalle erzak desteği yolla',
              effectHint: '-300 TL • Radar -%3 • +Ağ %1',
              replyFeedback: 'Halkın sevgisi kalkan oldu (Radar -%3).',
              balanceDelta: -300.0,
              radarDelta: -0.03,
              networkDelta: 0.01,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Selam söyle',
              effectHint: 'Radar -%1',
              replyFeedback: 'Mahallede sıcak bir izlenim bıraktın.',
              radarDelta: -0.01,
            ),
          ],
        ),
      ),

      // --- KUZGUN TEHDİTLERİ, ŞANTAJ & SOKAK SÖYLENTİLERİ (7) ---
      IntelMessageTemplate(
        templateId: 'intel_22_kuzgun_blackmail',
        isRivalRelated: true,
        build: (id, week) => ShadowMessageModel(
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
              label: 'Sus payı öde & dosyayı yak',
              effectHint: '-750 TL • Radar -%3',
              replyFeedback: 'Fotoğraflar imha edildi; şantaj kapandı (Radar -%3).',
              balanceDelta: -750.0,
              radarDelta: -0.03,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Blöfü gör, boyun eğme',
              effectHint: '+Ağ %2 • Radar +%4',
              replyFeedback: 'Kuzgunlara meydan okudun (+Ağ %2, Radar +%4).',
              networkDelta: 0.02,
              radarDelta: 0.04,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_23_kuzgun_turf',
        isRivalRelated: true,
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Kuzgun Ailesi',
          senderRole: 'Gizli Hat • #01',
          category: ShadowMessageCategory.rivalThreat,
          avatarImagePath: 'assets/images/char_kuzgun.jpg',
          body:
              'Bizim arka bahçemizde fazla hızlı büyüyorsun. Mülklerinin çevresinde adamlarımız dolaşmaya başladı.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Sert mesajla karşılık ver',
              effectHint: '+Ağ %3 • Radar +%3',
              replyFeedback: 'Sokaklar kimin patron olduğunu duydu (+Ağ %3).',
              networkDelta: 0.03,
              radarDelta: 0.03,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Güvenliği sessizce artır',
              effectHint: '-350 TL • Radar -%2',
              replyFeedback: 'Mülklerin çevresi sessizce sağlama alındı (Radar -%2).',
              balanceDelta: -350.0,
              radarDelta: -0.02,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_24_kuzgun_mole_warn',
        isRivalRelated: true,
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Karakol Köstebeği',
          senderRole: 'Emniyet Sızıntısı',
          category: ShadowMessageCategory.intelBrief,
          avatarImagePath: 'assets/images/savci_emre.jpg',
          body:
              'Mali Şube bu hafta Borsa ve kaçak emtia hesaplarını tarıyor. Radarını %70 üstüne çıkarma, baskın dosyası hazır.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Acil belge temizliği yaptır',
              effectHint: '-350 TL • Radar -%4',
              replyFeedback: 'Mali Şube taramasından temiz çıktın (Radar -%4).',
              balanceDelta: -350.0,
              radarDelta: -0.04,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Uyarıyı not al',
              effectHint: 'Radar -%1',
              replyFeedback: 'Köstebek nöbette kalmaya devam ediyor.',
              radarDelta: -0.01,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_25_street_whisper_raid',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Gece Gözcüsü',
          senderRole: 'Sokak Söylentisi',
          category: ShadowMessageCategory.intelBrief,
          avatarImagePath: 'assets/images/sec_night_watch.jpg',
          body:
              'Sivil plakalı iki araç dün gece dükkanların önünde fotoğraf çekti. Yakın zamanda bir yoklama gelebilir.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Plakaları sorgulat',
              effectHint: '-250 TL • Radar -%3 • +Ağ %1',
              replyFeedback: 'Araçların izi çözüldü, önlem alındı (Radar -%3).',
              balanceDelta: -250.0,
              radarDelta: -0.03,
              networkDelta: 0.01,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Gözünü açık tut',
              effectHint: 'Radar -%1',
              replyFeedback: 'Gözcüler teyakkuza geçti.',
              radarDelta: -0.01,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_26_kuzgun_poach_threat',
        isRivalRelated: true,
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Kuzgun Ailesi',
          senderRole: 'Şifreli Tehdit',
          category: ShadowMessageCategory.rivalThreat,
          avatarImagePath: 'assets/images/char_kuzgun.jpg',
          body:
              'Kurmaylarının ve adamlarının telefon numaraları bizde. Sadakatleri zayıfladığında ilk kapılarını biz çalarız.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Ekibine gizli prim dağıt',
              effectHint: '-500 TL • +Ağ %2 • Radar -%1',
              replyFeedback: 'Ekibin motivasyonu tazelendi (+Ağ %2).',
              balanceDelta: -500.0,
              networkDelta: 0.02,
              radarDelta: -0.01,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Hattı engelle',
              effectHint: 'Radar +%1',
              replyFeedback: 'Tehdit hattı kapatıldı ama Kuzgunlar pusuda.',
              radarDelta: 0.01,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_27_media_rumor',
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Nazlı Karahan Hattı',
          senderRole: 'Medya Kulisi',
          category: ShadowMessageCategory.societyInvite,
          avatarImagePath: 'assets/images/nazli_karahan.jpg',
          body:
              'Magazin muhabirleri yeni yükselen gizli sermayedarı konuşuyor. İstersen küçük bir hayır haberiyle algıyı lehine çevirelim.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'Pozitif PR haberi yaptır',
              effectHint: '-300 TL • Radar -%3 • +Ağ %1',
              replyFeedback: 'Basında "örnek iş insanı" haberleri çıktı (Radar -%3).',
              balanceDelta: -300.0,
              radarDelta: -0.03,
              networkDelta: 0.01,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Gözden uzak kalalım',
              effectHint: 'Radar -%1',
              replyFeedback: 'Medyadan uzak düşük profil korundu.',
              radarDelta: -0.01,
            ),
          ],
        ),
      ),
      IntelMessageTemplate(
        templateId: 'intel_28_kuzgun_parley',
        isRivalRelated: true,
        build: (id, week) => ShadowMessageModel(
          id: id,
          week: week,
          senderName: 'Arabulucu Sesi',
          senderRole: 'Tarafsız Kanal',
          category: ShadowMessageCategory.rivalThreat,
          avatarImagePath: 'assets/images/char_kuzgun.jpg',
          body:
              'Kuzgun Ailesi masaya oturmaya sıcak bakıyor. Ağ > Karşı Op ekranından ateşkes imzalarsan 5 hafta nefes alabilirsin.',
          quickReplies: const [
            MessageQuickReply(
              id: 'A',
              label: 'İyi niyet jesti gönder',
              effectHint: '-250 TL • Radar -%2 • +Ağ %1',
              replyFeedback: 'Arabulucu kanal açık tutuldu (Radar -%2).',
              balanceDelta: -250.0,
              radarDelta: -0.02,
              networkDelta: 0.01,
            ),
            MessageQuickReply(
              id: 'B',
              label: 'Ateşkes yok, devam',
              effectHint: '+Ağ %2 • Radar +%2',
              replyFeedback: 'Sert duruşun yeraltında yankılandı (+Ağ %2).',
              networkDelta: 0.02,
              radarDelta: 0.02,
            ),
          ],
        ),
      ),
    ];
  }
}
