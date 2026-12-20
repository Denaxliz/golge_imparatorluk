import '../models/region_model.dart';

List<RegionModel> createInitialRegions() {
  return [
    RegionModel(
      id: 'neighborhood',
      stageLabel: '1. AŞAMA',
      name: 'Mahalle / İlçe',
      requiredNetwork: 0.0,
      properties: [
        PropertyModel(
          id: 'bakery',
          title: 'Mahalle Fırını',
          subtitle: 'Sıradan vatandaş görünümü sağlar',
          price: 5.00,
          radarImpact: -0.02,
          networkGain: 0.03,
          inflationImpact: 0.01,
        ),
        PropertyModel(
          id: 'gallery',
          title: 'Köşedeki Galeri',
          subtitle: 'İlk vitrin varlığın • 3 Araba dahil',
          price: 25.00,
          radarImpact: 0.06,
          networkGain: 0.05,
          inflationImpact: 0.02,
        ),
        PropertyModel(
          id: 'warehouse',
          title: 'Eski Atölye & Depo',
          subtitle: 'Yeraltı buluşmaları için güvenli nokta',
          price: 60.00,
          radarImpact: 0.04,
          networkGain: 0.07,
          inflationImpact: 0.02,
        ),
      ],
    ),
    RegionModel(
      id: 'city',
      stageLabel: '2. AŞAMA',
      name: 'Şehir (Sanayi & Medya)',
      requiredNetwork: 0.25,
      properties: [
        PropertyModel(
          id: 'local_tv',
          title: 'Yerel TV & Gazete',
          subtitle: 'Kendi hakkındaki haberleri durdurur',
          price: 450.00,
          radarImpact: -0.04,
          networkGain: 0.10,
          inflationImpact: 0.03,
        ),
        PropertyModel(
          id: 'factory',
          title: 'Büyük Tekstil Fabrikası',
          subtitle: 'Şehirdeki istihdam ve nakit akışı',
          price: 1500.00,
          radarImpact: 0.09,
          networkGain: 0.12,
          inflationImpact: 0.05,
        ),
      ],
    ),
    RegionModel(
      id: 'region',
      stageLabel: '3. AŞAMA',
      name: 'Bölge (Enerji & Lojistik)',
      requiredNetwork: 0.50,
      properties: [
        PropertyModel(
          id: 'port',
          title: 'Ticari Liman & Gümrük',
          subtitle: 'Kayıt dışı mal ve döviz girişi',
          price: 6500.00,
          radarImpact: 0.12,
          networkGain: 0.13,
          inflationImpact: 0.07,
        ),
        PropertyModel(
          id: 'power_plant',
          title: 'Enerji Santrali',
          subtitle: 'Bölgenin şalteri senin elinde',
          price: 15000.00,
          radarImpact: 0.11,
          networkGain: 0.14,
          inflationImpact: 0.08,
        ),
      ],
    ),
    RegionModel(
      id: 'country',
      stageLabel: '4. AŞAMA',
      name: 'Ülke & Hükümet',
      requiredNetwork: 0.78,
      properties: [
        PropertyModel(
          id: 'media_holding',
          title: 'Ulusal Medya Holding',
          subtitle: 'Tüm ülke gündemini gölgeden yönetir',
          price: 35000.00,
          radarImpact: -0.08,
          networkGain: 0.16,
          inflationImpact: 0.06,
        ),
        PropertyModel(
          id: 'central_bank_link',
          title: 'Merkez Bankası Kontrolü',
          subtitle: 'Sistemsel hata dosyasını tamamen siler',
          price: 55000.00,
          radarImpact: -0.15,
          networkGain: 0.20,
          inflationImpact: -0.04,
        ),
      ],
    ),
  ];
}