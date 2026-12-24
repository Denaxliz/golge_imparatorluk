import '../models/contact_model.dart';

List<ContactModel> createInitialContacts() {
  return [
    // --- 1. AŞAMA: MAHALLE / İLÇE ---
    ContactModel(
      id: 'bank_clerk',
      name: 'Cemil Bey',
      role: 'Banka Şube Memuru',
      layer: ContactLayer.official,
      bribeCost: 1.50, // 1,50 TL
      radarImpact: -0.04,
      networkGain: 0.04,
      perk: 'Küçük hesap hareketlerini raporlamaz.',
      imagePath: 'assets/images/net_cemil_bey.jpg',
    ),
    ContactModel(
      id: 'tax_inspector',
      name: 'Ayşe Hanım',
      role: 'Vergi Dairesi Memuru',
      layer: ContactLayer.official,
      bribeCost: 12.00, // 12 TL
      radarImpact: -0.07,
      networkGain: 0.06,
      perk: 'Rutin denetim dosyalarını sümen altı eder.',
      imagePath: 'assets/images/net_ayse_hanim.jpg',
    ),
    ContactModel(
      id: 'street_boss',
      name: 'Kör Kemal',
      role: 'Yeraltı / Sokak Gücü',
      layer: ContactLayer.underground,
      bribeCost: 8.00, // 8 TL
      radarImpact: 0.05,
      networkGain: 0.08,
      perk: 'Şantaj dosyası toplar ve rakipleri korkutur.',
      imagePath: 'assets/images/char_kemal.jpg',
    ),
    ContactModel(
      id: 'local_boss_1',
      name: 'Salih Ağa',
      role: '1. KODOMAN • Galericiler Başkanı',
      layer: ContactLayer.boss,
      bribeCost: 85.00, // 85 TL
      radarImpact: 0.06,
      networkGain: 0.14,
      perk: 'Devralındığında mahalle galerileri ve yerel ağ sana geçer.',
      imagePath: 'assets/images/net_salih_aga.jpg',
    ),

    // --- 2. AŞAMA: ŞEHİR ---
    ContactModel(
      id: 'municipality_chief',
      name: 'Haluk Bey',
      role: 'Belediye İmar Müdürü',
      layer: ContactLayer.official,
      bribeCost: 320.00, // 320 TL
      radarImpact: -0.05,
      networkGain: 0.09,
      perk: 'Ruhsat ve imar izinlerini tek imzayla geçirir.',
      imagePath: 'assets/images/net_haluk_bey.jpg',
    ),
    ContactModel(
      id: 'police_chief',
      name: 'Müdür Rıfat',
      role: 'İl Emniyet Müdürü',
      layer: ContactLayer.official,
      bribeCost: 1200.00, // 1.200 TL
      radarImpact: -0.14,
      networkGain: 0.12,
      perk: 'Şafak operasyonlarını önceden haber verir, radarı düşürür.',
      imagePath: 'assets/images/net_mudur_rifat.jpg',
    ),

    // --- 3. AŞAMA: BÖLGE ---
    ContactModel(
      id: 'customs_broker',
      name: 'Arap Selim',
      role: 'Gümrük & Liman Aracısı',
      layer: ContactLayer.underground,
      bribeCost: 2800.00, // 2.800 TL
      radarImpact: 0.07,
      networkGain: 0.13,
      perk: 'Kayıt dışı döviz ve emtia transferini hızlandırır.',
      imagePath: 'assets/images/net_arap_selim.jpg',
    ),
    ContactModel(
      id: 'hacker_mert',
      name: 'Gölge Mert',
      role: 'Siber / Kara Para Uzmanı',
      layer: ContactLayer.underground,
      bribeCost: 4500.00, // 4.500 TL
      radarImpact: -0.12,
      networkGain: 0.15,
      perk: 'Banka sistemindeki şüpheli izleri temizler.',
      imagePath: 'assets/images/net_golge_mert.jpg',
    ),
    ContactModel(
      id: 'regional_boss_2',
      name: 'Turgut Bey',
      role: '2. KODOMAN • Bölge Sanayi Baronu',
      layer: ContactLayer.boss,
      bribeCost: 9500.00, // 9.500 TL
      radarImpact: 0.09,
      networkGain: 0.18,
      perk: 'Tüm bölge ticaretini ve nakit akışını kontrolüne verir.',
      imagePath: 'assets/images/net_turgut_bey.jpg',
    ),

    // --- 4. AŞAMA: ÜLKE ---
    ContactModel(
      id: 'country_boss_3',
      name: 'Büyük Patron',
      role: '3. KODOMAN • Gölge Kabine Lideri',
      layer: ContactLayer.boss,
      bribeCost: 28000.00, // 28.000 TL
      radarImpact: -0.10,
      networkGain: 0.25,
      perk: 'Devralındığında ülke bürokrasisi ve medya tamamen senin olur.',
      imagePath: 'assets/images/net_buyuk_patron.jpg',
    ),
  ];
}