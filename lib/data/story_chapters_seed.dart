import '../models/story_chapter_model.dart';

/// Gölge İmparatorluk oyununun 5 ana interaktif hikâye / senaryo bölümü.
class StoryChaptersSeed {
  static const List<StoryChapterModel> allChapters = [
    // BÖLÜM 1
    StoryChapterModel(
      id: 'story_ch1',
      chapterNumber: 1,
      title: 'İlk Çatlak',
      subtitle: 'Mahalledeki sessiz yükselişin ilk tanığı',
      narrativeText:
          'Arka arkaya devraldığın mülkler yerel kulislerde yankılandı. Araştırmacı gazeteci Defne Karaca elinde tapu fotokopileriyle masana oturdu: "Bu kadar hızlı büyüyen bir sermaye tesadüf olamaz. Ya bu hikâyeyi beraber yazarız ya da yarın sabah ilk sayfada adın geçer."',
      speakerName: 'Defne Karaca',
      speakerRole: 'Araştırmacı Gazeteci',
      imagePath: 'assets/images/defne_karaca_ilk_catlak.jpg',
      triggerHint: 'Mahalle Baronu rütbesi veya en az 3 mülk',
      choiceA: StoryChoice(
        id: 'A',
        label:
            '600 TL\'lik özel bir "danışmanlık" anlaşması yap; haber rafa kalksın, istihbarat akışı başlasın.',
        stampText: 'ANLAŞMA YAP',
        outcomeSummary:
            'Defne dosyayı rafa kaldırdı ve elindeki ilk şantaj dosyasını sana teslim etti.',
        tickerHeadline:
            'HİKÂYE • BÖLÜM 1: Yerel basında konuşulan "gizemli yatırımcı" dosyası aniden geri çekildi.',
        balanceDelta: -600.0,
        radarDelta: -0.05,
        networkDelta: 0.05,
        intelFilesDelta: 1,
      ),
      choiceB: StoryChoice(
        id: 'B',
        label:
            'Geri adım atma: "Elimdeki her tapu yasal" deyip özgüvenle gövde gösterisi yap.',
        stampText: 'MEYDAN OKU',
        outcomeSummary:
            'Sert duruşun mahallede saygı uyandırdı ve küçük bir ticari komisyon getirdi ama meraklı gözler arttı.',
        tickerHeadline:
            'HİKÂYE • BÖLÜM 1: Yeni yükselen iş insanı basın iddialarına sert yanıt verdi!',
        balanceDelta: 800.0,
        radarDelta: 0.04,
        prestigeDelta: 15,
      ),
    ),

    // BÖLÜM 2
    StoryChapterModel(
      id: 'story_ch2',
      chapterNumber: 2,
      title: 'Işıklar Altında',
      subtitle: 'Gölgeden cemiyetin sahnesine ilk adım',
      narrativeText:
          'Lüks tercihlerin ve artan prestijinle artık görünmez değilsin. Boğaz galalarının aranan ismi Ece Yalçın kapalı gala gecesinden özel davetiye gönderdi: "Bu gece tüm şehir orada olacak. Ya ön masada adını duyurursun ya da perde arkasından izlersin."',
      speakerName: 'Ece Yalçın',
      speakerRole: 'Cemiyet & Gala',
      imagePath: 'assets/images/story_ch2_lights.jpg',
      triggerHint: 'En az 1 lüks varlık veya Prestij ≥ 40',
      choiceA: StoryChoice(
        id: 'A',
        label:
            '1.200 TL bağışla ön masaya otur; cemiyetin yeni gücü olarak kendini tanıt.',
        stampText: 'SAHNEYE ÇIK',
        outcomeSummary:
            'Gecenin en çok konuşulan ismi oldun; prestijin ve ağ etkin hızla yükseldi.',
        tickerHeadline:
            'HİKÂYE • BÖLÜM 2: Boğaz galasında sürpriz bağış! Cemiyetin yeni yüzü tüm ışıkları üzerine çekti.',
        balanceDelta: -1200.0,
        radarDelta: 0.04,
        networkDelta: 0.06,
        prestigeDelta: 35,
      ),
      choiceB: StoryChoice(
        id: 'B',
        label:
            'Kameralardan uzak dur, kuliste fısıldanan sırları toplayıp sessizce ayrıl.',
        stampText: 'GÖLGEDE KAL',
        outcomeSummary:
            'Kimse fotoğrafını çekemedi; radar düştü ve kulisten değerli bir dosya kopardın.',
        tickerHeadline:
            'HİKÂYE • BÖLÜM 2: Cemiyet gecesinde görünmeden masaları yöneten gizemli isim merak uyandırdı.',
        radarDelta: -0.06,
        prestigeDelta: 10,
        intelFilesDelta: 1,
      ),
    ),

    // BÖLÜM 3
    StoryChapterModel(
      id: 'story_ch3',
      chapterNumber: 3,
      title: 'Köstebek Kokusu',
      subtitle: 'İçeriden sızan bir telefon kaydı',
      narrativeText:
          'Kurumsal avukat Av. Maya Demir gece yarısı acil bir dosya getirdi: "Adliye koridorlarından haber geldi. Ağına yakın bir isim, son haftalardaki transferlerden bahsetmiş. Ya sessiz bir temizlikle izleri sileriz ya da karşı tarafa ters tuzak kurarız."',
      speakerName: 'Av. Maya Demir',
      speakerRole: 'Kurumsal Avukat',
      imagePath: 'assets/images/story_ch3_mole.jpg',
      triggerHint: 'Hafta ≥ 10 veya en az 2 bağlı kişi',
      choiceA: StoryChoice(
        id: 'A',
        label:
            '1.800 TL harcayıp tüm dijital ve kâğıt izleri temizle; köstebeği sessizce sustur.',
        stampText: 'İZLERİ SİL',
        outcomeSummary:
            'Savcılık ön incelemesi delil bulamadan kapandı; eline ek bir istihbarat dosyası geçti.',
        tickerHeadline:
            'HİKÂYE • BÖLÜM 3: Mali inceleme dosyası "yetersiz delil" gerekçesiyle rafa kaldırıldı.',
        balanceDelta: -1800.0,
        radarDelta: -0.09,
        intelFilesDelta: 1,
      ),
      choiceB: StoryChoice(
        id: 'B',
        label:
            'Sahte bilgi sızdırıp köstebeği ve arkasındaki rakipleri kendi silahlarıyla vur.',
        stampText: 'KARŞI TUZAK',
        outcomeSummary:
            'Tuzak kusursuz çalıştı; 2 yeni şantaj dosyası ve güçlü ağ kontrolü kazandın ama dikkat çektin.',
        tickerHeadline:
            'HİKÂYE • BÖLÜM 3: Yeraltı kulislerinde beklenmedik sızıntı! Dengeler bir gecede değişti.',
        radarDelta: 0.05,
        networkDelta: 0.08,
        intelFilesDelta: 2,
      ),
    ),

    // BÖLÜM 4
    StoryChapterModel(
      id: 'story_ch4',
      chapterNumber: 4,
      title: 'Büyük Pazarlık',
      subtitle: 'Bölgeler arası gizli konsorsiyum teklifi',
      narrativeText:
          'Bölgesel gücün artık büyük finans çevrelerinin radarında. Holding Başkan Yardımcısı Selin Arslan kapalı toplantıda masaya bir sözleşme koydu: "Bölge ihalelerinde fonlarımızla ortak hareket edersen sermayen katlanır. Ama ortaklık, gölgedeki izini büyütür."',
      speakerName: 'Selin Arslan',
      speakerRole: 'Holding Başkan Yardımcısı',
      imagePath: 'assets/images/story_ch4_bargain.jpg',
      triggerHint: 'Bölge Ağı / Gölge Kurul rütbesi veya en az 2 bölge',
      choiceA: StoryChoice(
        id: 'A',
        label:
            'Gizli konsorsiyuma imza at; 4.500 TL sermaye akışı ve bölgesel ağ desteği al.',
        stampText: 'İMZALA',
        outcomeSummary:
            'Uluslararası fon akışı kasanı doldurdu; ağın ve prestijin sıçradı, radar biraz ısındı.',
        tickerHeadline:
            'HİKÂYE • BÖLÜM 4: Dev uluslararası fon bölgesel ticaret hatlarına gizli ortak oldu!',
        balanceDelta: 4500.0,
        radarDelta: 0.06,
        networkDelta: 0.09,
        prestigeDelta: 30,
      ),
      choiceB: StoryChoice(
        id: 'B',
        label:
            'Bağımsızlığını koru: "Kimseye bağlı olmam" deyip kulis belgelerini kendi lehine çevir.',
        stampText: 'BAĞIMSIZ KAL',
        outcomeSummary:
            'Tam bağımsızlık duruşun efsaneleşti; prestijin yükseldi, radar düştü ve 2 dosya topladın.',
        tickerHeadline:
            'HİKÂYE • BÖLÜM 4: Yerli gölge sermayesi yabancı konsorsiyum teklifini geri çevirdi!',
        radarDelta: -0.05,
        prestigeDelta: 45,
        intelFilesDelta: 2,
      ),
    ),

    // BÖLÜM 5
    StoryChapterModel(
      id: 'story_ch5',
      chapterNumber: 5,
      title: 'Şehrin Sahibi',
      subtitle: 'Boğaz\'da son zirve ve imparatorluğun yüzü',
      narrativeText:
          'Boğaz\'a bakan tarihi yalının üst katında tüm büyük oyuncular sessizce senin sözünü bekliyor. Gölge Kurul Sözcüsü son soruyu yöneltti: "Artık tüm ipler elinde. Bu imparatorluğu görünmez bir gölge olarak mı yöneteceksin, yoksa adını şehrin her duvarına mı kazıyacaksın?"',
      speakerName: 'Gölge Kurul Sözcüsü',
      speakerRole: 'Boğaz Yalı Zirvesi',
      imagePath: 'assets/images/luxury_mansion.jpg',
      triggerHint: 'İmparator rütbesi veya Prestij ≥ 250',
      choiceA: StoryChoice(
        id: 'A',
        label:
            'Gölge İmparator ol: 10.000 TL gizli rezerv aç, tüm izleri sıfırla ve perde arkasından hükmet.',
        stampText: 'GÖLGE İMPARATOR',
        outcomeSummary:
            'Adın kayıtlardan silindi, kasan ve ağın zirveye ulaştı. Artık görünmez ama mutlak güçsün.',
        tickerHeadline:
            'HİKÂYE • FİNAL: Boğaz zirvesinin ardından piyasalar ve bürokrasi tek bir sessiz merkeze bağlandı.',
        balanceDelta: 10000.0,
        radarDelta: -0.12,
        networkDelta: 0.10,
        intelFilesDelta: 2,
      ),
      choiceB: StoryChoice(
        id: 'B',
        label:
            'Şehrin Taçsız Kralı ol: 7.500 TL fonla adını cemiyete ve tarihe altın harflerle yazdır.',
        stampText: 'ŞEHRİN SAHİBİ',
        outcomeSummary:
            'Şehir artık senin adını konuşuyor; prestijin efsanevi seviyeye ulaştı ve ağın mutlak hâkimiyet kurdu.',
        tickerHeadline:
            'HİKÂYE • FİNAL: Yeni dönemin tartışmasız lideri Boğaz\'daki tarihi gecede taçlandı!',
        balanceDelta: 7500.0,
        radarDelta: 0.05,
        networkDelta: 0.12,
        prestigeDelta: 100,
      ),
    ),
  ];

  static StoryChapterModel? findById(String id) {
    for (final ch in allChapters) {
      if (ch.id == id) return ch;
    }
    return null;
  }
}
