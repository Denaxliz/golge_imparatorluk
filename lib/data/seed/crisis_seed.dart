import '../models/crisis_card_model.dart';

const List<CrisisCardModel> initialCrisisDeck = [
  CrisisCardModel(
    id: 'c1',
    source: 'MAHALLE DEDİKODUSU',
    title: 'Eski Lise Arkadaşı Şüphelendi',
    description:
        'Kahvede otururken eski arkadaşın saatine baktı: "Oğlum şu 5 TL\'lik galeriyi alan gizemli adamla aynı saati takıyorsun, hayırdır?"',
    optionA: CrisisChoice(
      label: '5 Kuruş verip "Ortağımsın, ağzını kapalı tut" de.',
      stampText: 'SUSTUR',
      resultMessage: 'Arkadaşın artık gözün kulağın ama ağzı sıkı kalacak mı?',
      balanceDelta: -0.05,
      networkDelta: 0.06,
      loyaltyDelta: -0.03,
    ),
    optionB: CrisisChoice(
      label: '"Çakma bu saat, pazardan 0,20 Pul\'a aldım" deyip geçiştir.',
      stampText: 'İNKAR ET',
      resultMessage: 'İnanmış gibi yaptı ama gözleri hâlâ üstünde.',
      radarDelta: 0.04,
      loyaltyDelta: 0.01,
    ),
  ),
  CrisisCardModel(
    id: 'c2',
    source: 'MERKEZ BANKASI',
    title: 'Gece Yarısı Güncellemesi Söylentisi',
    description:
        'İçeriden bir memur fısıldadı: "Sistemdeki sıfırlama anomalilerini temizlemek için bu gece bakım yapılabilir!"',
    optionA: CrisisChoice(
      label: '10 TL rüşvet ver, hesabının güncelleme dışında kalmasını sağla.',
      stampText: 'GİZLE',
      resultMessage: 'Hesabın bu haftalık radardan kaçırıldı.',
      balanceDelta: -10.0,
      radarDelta: -0.05,
      networkDelta: 0.08,
    ),
    optionB: CrisisChoice(
      label: 'Risk al ve hiçbir şey yapma; iz bırakmak daha tehlikeli.',
      stampText: 'BEKLE',
      resultMessage: 'Bakım ertelendi, şansın yaver gitti ama stres arttı.',
      radarDelta: 0.06,
      loyaltyDelta: -0.02,
    ),
  ),
  CrisisCardModel(
    id: 'c3',
    source: 'YEREL GAZETE',
    title: '"Mahallede Gizemli Alıcı" Manşeti',
    description:
        'Yerel bir muhabir, fırın ve galerinin aynı hafta el değiştirdiğini fark etmiş. Yarın baskıya girmek üzere.',
    optionA: CrisisChoice(
      label: 'Gazeteyi 25 TL\'ye gizlice satın al, haberi çöpe at.',
      stampText: 'SATIN AL',
      resultMessage: 'Haber hiç basılmadı. Artık yerel medyada elin var!',
      balanceDelta: -25.0,
      radarDelta: -0.08,
      networkDelta: 0.12,
      inflationDelta: 0.03,
    ),
    optionB: CrisisChoice(
      label: 'Yeraltı bağlantılarıyla muhabire "gözdağı" verdir.',
      stampText: 'KORKUT',
      resultMessage: 'Muhabir haberi sildi ama emniyete küçük bir not düştü.',
      radarDelta: 0.05,
      networkDelta: 0.04,
      loyaltyDelta: -0.05,
    ),
  ),
  CrisisCardModel(
    id: 'c4',
    source: 'VERGİ DAİRESİ',
    title: 'Rutin Denetim Çağrısı',
    description:
        'Sıradan bir memur, son 1 ayda hesabındaki ufak hareketlilik için imza atmanı istiyor.',
    optionA: CrisisChoice(
      label: '2 TL\'lik zarfı dosya arasına bırakıp dosyayı kapat.',
      stampText: 'RÜŞVET',
      resultMessage: 'Memur gülümsedi, dosyan "TEMİZ" damgası yedi.',
      balanceDelta: -2.0,
      radarDelta: -0.06,
      networkDelta: 0.05,
    ),
    optionB: CrisisChoice(
      label: 'Sıradan vatandaş gibi ifade ver, sadece 50 Pul\'luk maaş bordronu göster.',
      stampText: 'ROL YAP',
      resultMessage: 'Şüphelenmediler ama işlem kayıtların biraz daha incelenecek.',
      radarDelta: 0.03,
      loyaltyDelta: 0.02,
    ),
  ),
  CrisisCardModel(
    id: 'c5',
    source: 'YERALTI AĞI',
    title: 'Kara Borsa Teklifi',
    description:
        'Bölgenin eski kabadayılarından biri aradı: "Elinde iyi para varmış. İstersen rakip kodomanın deposunu bu gece kapattıralım."',
    optionA: CrisisChoice(
      label: '1,50 TL öde ve operasyona onay ver.',
      stampText: 'OPERASYON',
      resultMessage: 'Rakip panikledi! Artık mahallede senden habersiz yaprak kımıldamıyor.',
      balanceDelta: -1.50,
      radarDelta: 0.07,
      networkDelta: 0.10,
      loyaltyDelta: -0.04,
    ),
    optionB: CrisisChoice(
      label: 'Reddet: "Ben temiz iş yaparım, başımı belaya sokma."',
      stampText: 'REDDET',
      resultMessage: 'Güvenli oynadın ama yeraltı seni "korkak" olarak gördü.',
      radarDelta: -0.03,
      networkDelta: -0.02,
      loyaltyDelta: 0.04,
    ),
  ),
];