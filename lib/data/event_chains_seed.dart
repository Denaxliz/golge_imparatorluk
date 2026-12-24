import '../models/event_chain_model.dart';

/// 3 haftaya yayılan 2 adet çok aşamalı mini görev / olay zinciri.
class EventChainsSeed {
  static const EventChainModel lostContainer = EventChainModel(
    id: 'chain_lost_container',
    title: 'Kayıp Konteyner',
    badgeLabel: 'LİMAN OPERASYONU',
    coverImagePath: 'assets/images/feat_event_container.jpg',
    minStartWeek: 3,
    stages: [
      EventChainStage(
        stageNumber: 1,
        stageTitle: '1. Hafta • Limanda Sahipsiz Kargo',
        description:
            'Ambarlı Limanı\'nda belgeleri kayıp, mühürlü bir VIP konteyner bekliyor. Muhbirin bunun yüksek değerli bir yük olduğunu fısıldadı.',
        choiceA: EventChainChoice(
          id: 'A',
          label: '400 TL ile liman gözcüsü tut ve konteyneri takibe al.',
          stampText: 'İLGİLEN',
          outcomeText:
              'Konteyner takibe alındı; gelecek hafta gümrük aşaması başlayacak.',
          tickerHeadline:
              'LİMAN KULİSİ: Ambarlı\'da sahipsiz bir konteyner gizli gözetim altına alındı.',
          cleanCashDelta: -400.0,
          networkDelta: 0.02,
        ),
        choiceB: EventChainChoice(
          id: 'B',
          label: 'Tuzak olabilir — dosyayı bırak ve uzak dur.',
          stampText: 'BIRAK',
          outcomeText: 'Riskli operasyondan uzak durdun (Radar -%2).',
          tickerHeadline:
              'LİMAN: Sahipsiz konteyner devlet gümrük deposuna çekildi.',
          endsChainImmediately: true,
          radarDelta: -0.02,
        ),
      ),
      EventChainStage(
        stageNumber: 2,
        stageTitle: '2. Hafta • Gümrük Kapısı',
        description:
            'Konteyneri limandan çıkarmak için gümrük amirinin imzası şart. Ya ciddi bir zarf uzatacaksın ya da eski açıklarını kullanacaksın.',
        choiceA: EventChainChoice(
          id: 'A',
          label: 'Gümrükçüye 1.200 TL rüşvet verip temiz çıkış evrakı al.',
          stampText: 'RÜŞVET VER',
          outcomeText:
              'Evraklar eksiksiz imzalandı; haftaya konteyner depona inecek!',
          tickerHeadline:
              'GÜMRÜK: Gece vardiyasında beklenmedik bir kargo geçişi onaylandı.',
          cleanCashDelta: -1200.0,
          radarDelta: -0.02,
        ),
        choiceB: EventChainChoice(
          id: 'B',
          label: 'Eski kamera kayıtlarıyla şantaj yapıp ücretsiz imzalat.',
          stampText: 'ŞANTAJ YAP',
          outcomeText:
              'Gümrükçü korkuyla imzaladı; masrafsız geçtin ama şüphe arttı.',
          tickerHeadline:
              'GÜMRÜK KULİSİ: Liman müdürünün ani imzası müfettişlerin dikkatini çekti.',
          radarDelta: 0.05,
          networkDelta: 0.03,
        ),
      ),
      EventChainStage(
        stageNumber: 3,
        stageTitle: '3. Hafta • Mühür Kırılıyor (Final)',
        description:
            'Konteyner gece yarısı gizli depona ulaştı! İçinden kayıt dışı değerli madenler ve nadir koleksiyon parçaları çıktı.',
        choiceA: EventChainChoice(
          id: 'A',
          label: 'Yükü Kara Borsa\'da elden çıkar (+6.500 TL İzli Para & +1 Dosya).',
          stampText: 'NAKDE ÇEVİR',
          outcomeText:
              'Kayıp Konteyner tamamlandı: +6.500 TL İzli Para ve +1 Şantaj Dosyası!',
          tickerHeadline:
              'SON DAKİKA: Yeraltı piyasasına gece yarısı dev miktarda değerli yük indi!',
          dirtyCashDelta: 6500.0,
          intelFilesDelta: 1,
          radarDelta: 0.04,
        ),
        choiceB: EventChainChoice(
          id: 'B',
          label: 'Nadir parçayı koleksiyona kat (+85 Prestij & +2.500 TL Temiz).',
          stampText: 'KOLEKSİYONA AL',
          outcomeText:
              'Kayıp Konteyner tamamlandı: +85 Prestij ve +2.500 TL temiz gelir!',
          tickerHeadline:
              'CEMİYET: Gizemli bir koleksiyoner nadir bir eseri servetine kattı!',
          cleanCashDelta: 2500.0,
          prestigeDelta: 85,
        ),
      ),
    ],
  );

  static const EventChainModel oldPartnerReturn = EventChainModel(
    id: 'chain_old_partner',
    title: 'Eski Ortağın Dönüşü',
    badgeLabel: 'YERALTI HİKÂYESİ',
    coverImagePath: 'assets/images/feat_event_container.jpg',
    minStartWeek: 7,
    stages: [
      EventChainStage(
        stageNumber: 1,
        stageTitle: '1. Hafta • Yıllar Sonra Gelen Telefon',
        description:
            'Yıllar önce yurt dışına çıkan eski ortağın Selçuk şehre döndü ve seninle gizli bir otel odasında görüşmek istiyor.',
        choiceA: EventChainChoice(
          id: 'A',
          label: 'Görüşmeyi kabul et ve teklifini dinle.',
          stampText: 'GÖRÜŞ',
          outcomeText:
              'Selçuk büyük bir ihale ağı getirdi; gelecek hafta karar vereceksin.',
          tickerHeadline:
              'KULİS: Şehrin eski simalarından biri gece yarısı sessizce geri döndü.',
          networkDelta: 0.02,
        ),
        choiceB: EventChainChoice(
          id: 'B',
          label: 'Görüşmeyi reddet, geçmişle bağı tamamen kes.',
          stampText: 'REDDET',
          outcomeText: 'Eski ortağını kapıdan çevirdin; izlerin temiz kaldı.',
          tickerHeadline:
              'YERALTI: Eski bir iş birliği teklifi daha masaya oturmadan kapandı.',
          endsChainImmediately: true,
          radarDelta: -0.02,
        ),
      ),
      EventChainStage(
        stageNumber: 2,
        stageTitle: '2. Hafta • Ortaklık mı, Tuzak mı?',
        description:
            'Selçuk bölge tüccarlarının listesini masaya koydu ama hareketleri huzursuz. Onunla ortak mı olacaksın, yoksa elindeki bilgileri mi alacaksın?',
        choiceA: EventChainChoice(
          id: 'A',
          label: '1.500 TL sermaye koyup ortaklığa gir (+%5 Ağ).',
          stampText: 'ORTAK OL',
          outcomeText: 'Ortaklık imzalandı; haftaya büyük dağıtım yapılacak.',
          tickerHeadline:
              'TİCARET KULİSİ: Yeraltında sürpriz bir ortaklık kurulduğu konuşuluyor.',
          cleanCashDelta: -1500.0,
          networkDelta: 0.05,
        ),
        choiceB: EventChainChoice(
          id: 'B',
          label: 'Ters tuzak kur ve telefon kayıtlarını ele geçir (+1 Dosya).',
          stampText: 'TUZAĞA DÜŞÜR',
          outcomeText:
              'Selçuk\'un gizli kayıtlarını kopyaladın; haftaya son koz sende!',
          tickerHeadline:
              'SIZINTI: Eski bir yeraltı figürünün şifreli defteri el değiştirdi.',
          intelFilesDelta: 1,
          radarDelta: 0.03,
        ),
      ),
      EventChainStage(
        stageNumber: 3,
        stageTitle: '3. Hafta • Son Hesaplaşma (Final)',
        description:
            'Üç haftalık satranç sona erdi. Tüm ticari bağlantıları üzerine geçirip güç gösterebilir ya da sessizce temiz çıkış yapabilirsin.',
        choiceA: EventChainChoice(
          id: 'A',
          label: 'Tüm ağı devral (+%10 Ağ & +3.500 TL • Radar +%4).',
          stampText: 'AĞI DEVRAL',
          outcomeText:
              'Eski Ortağın Dönüşü tamamlandı: +%10 Ağ ve +3.500 TL kazandın!',
          tickerHeadline:
              'SON DAKİKA: Bölgedeki eski ticaret ağı tek bir gölge patrona bağlandı!',
          cleanCashDelta: 3500.0,
          networkDelta: 0.10,
          radarDelta: 0.04,
        ),
        choiceB: EventChainChoice(
          id: 'B',
          label: 'İhanet riskini sıfırla, temiz çıkış yap (Radar -%6 & +1 Dosya).',
          stampText: 'TEMİZ ÇIKIŞ',
          outcomeText:
              'Operasyonu tertemiz kapattın: Radar -%6, +%4 Ağ ve +1 Şantaj Dosyası!',
          tickerHeadline:
              'KULİS: Sessiz anlaşmayla eski defterler tamamen kapatıldı.',
          networkDelta: 0.04,
          radarDelta: -0.06,
          intelFilesDelta: 1,
        ),
      ),
    ],
  );

  static const List<EventChainModel> allChains = [
    lostContainer,
    oldPartnerReturn,
  ];

  static EventChainModel? findById(String? id) {
    if (id == null) return null;
    for (final c in allChains) {
      if (c.id == id) return c;
    }
    return null;
  }
}
