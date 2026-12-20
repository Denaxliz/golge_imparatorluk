import '../models/contact_model.dart';

List<ContactModel> createInitialContacts() {
  return [
    ContactModel(
      id: 'bank_clerk',
      name: 'Cemil Bey',
      role: 'Banka Şube Memuru',
      layer: ContactLayer.official,
      bribeCost: 0.05, // 5 Kuruş
      radarImpact: -0.04,
      networkGain: 0.05,
      perk: 'Küçük hesap hareketlerini raporlamaz.',
    ),
    ContactModel(
      id: 'tax_inspector',
      name: 'Ayşe Hanım',
      role: 'Vergi Dairesi Memuru',
      layer: ContactLayer.official,
      bribeCost: 1.50, // 1,50 TL
      radarImpact: -0.08,
      networkGain: 0.08,
      perk: 'Rutin denetim dosyalarını sümen altı eder.',
    ),
    ContactModel(
      id: 'street_boss',
      name: 'Kör Kemal',
      role: 'Yeraltı / Sokak Gücü',
      layer: ContactLayer.underground,
      bribeCost: 0.80, // 80 Kuruş
      radarImpact: 0.05,
      networkGain: 0.10,
      perk: 'Şantaj dosyası toplar ve rakipleri korkutur.',
    ),
    ContactModel(
      id: 'local_boss_1',
      name: 'Salih Ağa',
      role: '1. KODOMAN • Galericiler Başkanı',
      layer: ContactLayer.boss,
      bribeCost: 18.00, // 18 TL
      radarImpact: 0.06,
      networkGain: 0.25,
      perk: 'Devralındığında tüm mahalle galerileri ve ağı sana geçer.',
    ),
  ];
}