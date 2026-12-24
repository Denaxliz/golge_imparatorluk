import 'package:material_ui/material_ui.dart';
import '../models/advisor_dilemma_model.dart';
import '../models/advisor_model.dart';

/// 4 çekirdek kurmay (`serdar_ozturk`, `nazli_karahan`, `savci_emre`, `kaptan_murat`)
/// için her birine özel 5 farklı replik ve kişisel olay (toplam 20 özgün olay).
class AdvisorDilemmasSeed {
  static List<AdvisorDilemmaEvent> eventsForAdvisor(AdvisorModel adv) {
    switch (adv.role) {
      case AdvisorRole.accountant:
        return [
          AdvisorDilemmaEvent(
            id: 'dilemma_serdar_01',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Bilanço Sızıntısı & Çift Maaş Teklifi',
            description:
                '"Patron, Kuzgun\'un avukatları az önce aradı; gizli offshore bilançolarını verirsem çift maaş teklif ediyorlar. Ne yapalım?"',
            options: const [
              AdvisorDilemmaOption(
                id: 'pay_hush',
                label: 'Özel İkramiye Ver & Kayıtları Kilitle',
                effectSummary: '-1.200 TL • Sadakat +22% • Radar -%2',
                outcomeNote:
                    'Serdar Öztürk teklifi reddedip defterleri şifreledi (Sadakat +22%).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1200.0,
                loyaltyDelta: 22.0,
                radarDelta: -0.02,
              ),
              AdvisorDilemmaOption(
                id: 'counter_trap',
                label: 'Sahte Bilanço Sızdır (Karşı Hamle)',
                effectSummary: '-450 TL • Sadakat +10% • +1 Şantaj Dosyası • Radar +%3',
                outcomeNote:
                    'Serdar Kuzgunlara sahte defter verip arabulucuyu deşifre etti (+1 Dosya)!',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -450.0,
                loyaltyDelta: 10.0,
                radarDelta: 0.03,
                intelFilesDelta: 1,
              ),
              AdvisorDilemmaOption(
                id: 'risk_loyalty',
                label: 'Ödeme Yapma, Sadakatini Test Et',
                effectSummary: 'Ücretsiz • Sadakat -22% • Radar +%4',
                outcomeNote:
                    'Serdar kendini güvensiz hissetti; bir fatura kopyası dışarı sızdı (Sadakat -22%).',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -22.0,
                radarDelta: 0.04,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_serdar_02',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Offshore Hesapta Bloke Uyarısı',
            description:
                '"Patron, yurtdışı muhabir banka paravan şirketlerden birini işaretledi. Hızlıca belge yenilemezsek transferler incelenebilir."',
            options: const [
              AdvisorDilemmaOption(
                id: 'renew_shell',
                label: 'Yeni Paravan Şirket Kur',
                effectSummary: '-1.400 TL • Sadakat +16% • Radar -%4',
                outcomeNote:
                    'Serdar tüm nakdi temiz paravan hesaba taşıdı (Radar -%4).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1400.0,
                loyaltyDelta: 16.0,
                radarDelta: -0.04,
              ),
              AdvisorDilemmaOption(
                id: 'split_cash',
                label: 'Parayı Küçük Hesaplara Böl',
                effectSummary: '+500 TL Faiz • Sadakat +6% • Radar +%2',
                outcomeNote:
                    'Hesaplar bölündü ve kur farkından +500 TL kazanıldı.',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: 500.0,
                loyaltyDelta: 6.0,
                radarDelta: 0.02,
              ),
              AdvisorDilemmaOption(
                id: 'delay_fix',
                label: 'Şimdilik Bekle, Masraf Çıkarma',
                effectSummary: 'Ücretsiz • Sadakat -18% • Radar +%5',
                outcomeNote:
                    'Banka uyarısı maliyeye yansıdı; Serdar tedirgin (Radar +%5).',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -18.0,
                radarDelta: 0.05,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_serdar_03',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Eski Stajyerin Kara Defter Şantajı',
            description:
                '"Ofiste çalışan eski bir stajyer yedek flash belleği kopyalamış. Sessiz kalması için nakit istiyor, yoksa basına gidecek."',
            options: const [
              AdvisorDilemmaOption(
                id: 'buy_drive',
                label: 'Sus Payı Öde & Belleği Al',
                effectSummary: '-900 TL • Sadakat +18% • Radar -%2',
                outcomeNote:
                    'Bellek imha edildi; Serdar\'ın ofisi temizlendi (Sadakat +18%).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -900.0,
                loyaltyDelta: 18.0,
                radarDelta: -0.02,
              ),
              AdvisorDilemmaOption(
                id: 'scare_intern',
                label: 'Ağ Adamlarını Kapısına Gönder',
                effectSummary: 'Ücretsiz • Sadakat +8% • Ağ +%1 • Radar +%4',
                outcomeNote:
                    'Stajyer korkup belleği teslim etti ama sokakta dedikodu çıktı (Radar +%4).',
                accentColor: Color(0xFFD4AF37),
                loyaltyDelta: 8.0,
                networkDelta: 0.01,
                radarDelta: 0.04,
              ),
              AdvisorDilemmaOption(
                id: 'blame_serdar',
                label: 'Hatanı Kendin Kapat De',
                effectSummary: 'Ücretsiz • Sadakat -24% • Radar +%3',
                outcomeNote:
                    'Serdar krizi kendi cebinden kapattı ama sana kırıldı (Sadakat -24%).',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -24.0,
                radarDelta: 0.03,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_serdar_04',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Vergi Müfettişiyle Gizli Akşam Yemeği',
            description:
                '"Üniversiteden bir dönem arkadaşım şimdi başmüfettiş. Akşam yemeğinde inceleme takvimini konuşabiliriz ama masrafı ağır."',
            options: const [
              AdvisorDilemmaOption(
                id: 'host_dinner',
                label: 'Lüks Yemeği Finanse Et',
                effectSummary: '-1.000 TL • Sadakat +15% • Radar -%5',
                outcomeNote:
                    'Başmüfettiş denetim listesini erteledi (Radar -%5, Sadakat +15%).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1000.0,
                loyaltyDelta: 15.0,
                radarDelta: -0.05,
              ),
              AdvisorDilemmaOption(
                id: 'record_dinner',
                label: 'Yemeği Gizlice Kayda Al',
                effectSummary: '-500 TL • +1 Şantaj Dosyası • Sadakat -8% • Radar +%2',
                outcomeNote:
                    'Başmüfettiş hakkında güçlü bir şantaj dosyası elde ettin (+1 Dosya)!',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -500.0,
                loyaltyDelta: -8.0,
                radarDelta: 0.02,
                intelFilesDelta: 1,
              ),
              AdvisorDilemmaOption(
                id: 'cancel_dinner',
                label: 'Buluşmayı İptal Et',
                effectSummary: 'Ücretsiz • Sadakat -10%',
                outcomeNote:
                    'Fırsat kaçtı; Serdar gereksiz temkinli davrandığını düşünüyor.',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -10.0,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_serdar_05',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Kripto Aklama Komisyon Pazarlığı',
            description:
                '"Patron, yeni bir kripto aracısı yüksek tutarlı hızlı aklama teklif ediyor. Kâr büyük ama iz bırakma riski var."',
            options: const [
              AdvisorDilemmaOption(
                id: 'safe_audit',
                label: 'Sadece Temiz Kârı Al',
                effectSummary: '+600 TL • Sadakat +12% • Radar -%1',
                outcomeNote:
                    'Serdar güvenli komisyondan +600 TL temiz kâr yazdı.',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: 600.0,
                loyaltyDelta: 12.0,
                radarDelta: -0.01,
              ),
              AdvisorDilemmaOption(
                id: 'big_cut',
                label: 'Büyük Hacimle Gir',
                effectSummary: '+1.800 TL • Sadakat +8% • Radar +%5',
                outcomeNote:
                    'Kripto operasyonu +1.800 TL getirdi ancak siber radar yükseldi.',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: 1800.0,
                loyaltyDelta: 8.0,
                radarDelta: 0.05,
              ),
              AdvisorDilemmaOption(
                id: 'cut_serdar_share',
                label: 'Serdar\'ın Payını Kıs',
                effectSummary: '+400 TL • Sadakat -20%',
                outcomeNote:
                    'Ekstra nakit aldın ama Serdar\'ın sadakati sert düştü (-%20).',
                accentColor: Color(0xFFFF6B6B),
                balanceDelta: 400.0,
                loyaltyDelta: -20.0,
              ),
            ],
          ),
        ];

      case AdvisorRole.mediaMogul:
        return [
          AdvisorDilemmaEvent(
            id: 'dilemma_nazli_01',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Gece Bülteni Şantajı',
            description:
                '"Rakip medya grubu eski bir ses kaydımı ele geçirdi; senin aleyhine manşet atmazsam yarın yayınlayacaklarmış."',
            options: const [
              AdvisorDilemmaOption(
                id: 'buy_silence',
                label: 'Kaydı Satın Al & Sustur',
                effectSummary: '-1.500 TL • Sadakat +20% • Radar -%3',
                outcomeNote:
                    'Kayıt yayınlanmadan imha edildi; Nazlı Karahan sana minnettar.',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1500.0,
                loyaltyDelta: 20.0,
                radarDelta: -0.03,
              ),
              AdvisorDilemmaOption(
                id: 'counter_press',
                label: 'Karşı Magazin Bombası Patlat',
                effectSummary: '-500 TL • Sadakat +12% • Ağ +%2 • Radar +%3',
                outcomeNote:
                    'Nazlı rakip yayın yönetmenini skandalla düşürdü (Ağ +%2).',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -500.0,
                loyaltyDelta: 12.0,
                radarDelta: 0.03,
                networkDelta: 0.02,
              ),
              AdvisorDilemmaOption(
                id: 'ignore_media',
                label: 'Kendi Haline Bırak',
                effectSummary: 'Ücretsiz • Sadakat -24% • Radar +%5',
                outcomeNote:
                    'Yayın krizi büyüdü ve Nazlı\'nın güveni ağır darbe aldı.',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -24.0,
                radarDelta: 0.05,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_nazli_02',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Rakip Kanaldan Transfer Teklifi',
            description:
                '"Kuzgun destekli yeni haber kanalı bana genel yayın yönetmenliği teklif etti. Senin yanında kalmam için bütçeyi büyütmeliyiz."',
            options: const [
              AdvisorDilemmaOption(
                id: 'match_offer',
                label: 'Medya Fonunu Artır & Tut',
                effectSummary: '-1.300 TL • Sadakat +24% • Ağ +%2',
                outcomeNote:
                    'Nazlı teklifi reddedip senin kanalında kaldı (Sadakat +24%).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1300.0,
                loyaltyDelta: 24.0,
                networkDelta: 0.02,
              ),
              AdvisorDilemmaOption(
                id: 'double_agent',
                label: 'Görüşmeye Git & Bilgi Sızdır',
                effectSummary: '-400 TL • +1 Şantaj Dosyası • Sadakat +8% • Radar +%2',
                outcomeNote:
                    'Nazlı rakip kanalın finansör listesini kopyaladı (+1 Dosya)!',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -400.0,
                loyaltyDelta: 8.0,
                radarDelta: 0.02,
                intelFilesDelta: 1,
              ),
              AdvisorDilemmaOption(
                id: 'refuse_raise',
                label: 'Bütçe Artışı Yok De',
                effectSummary: 'Ücretsiz • Sadakat -22%',
                outcomeNote:
                    'Nazlı teklifi reddetti ama ciddi biçimde soğudu (Sadakat -22%).',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -22.0,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_nazli_03',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Paparazzi Arşivinde Gizli Kareler',
            description:
                '"Boğaz\'daki gizli toplantıdan çekilmiş fotoğraflar bir ajansa düştü. Baskıdan önce ajansı satın alabiliriz."',
            options: const [
              AdvisorDilemmaOption(
                id: 'buy_agency',
                label: 'Fotoğrafları Ajansla Birlikte Al',
                effectSummary: '-1.100 TL • Sadakat +16% • Radar -%4',
                outcomeNote:
                    'Negatifler tamamen yok edildi, radar baskısı düştü (Radar -%4).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1100.0,
                loyaltyDelta: 16.0,
                radarDelta: -0.04,
              ),
              AdvisorDilemmaOption(
                id: 'spin_charity',
                label: 'Haberi Hayır Buluşması Diye Çevir',
                effectSummary: '-350 TL • Sadakat +10% • Radar -%2',
                outcomeNote:
                    'Nazlı harika bir PR kurgusuyla krizi fırsata çevirdi.',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -350.0,
                loyaltyDelta: 10.0,
                radarDelta: -0.02,
              ),
              AdvisorDilemmaOption(
                id: 'let_publish',
                label: 'Yayınlasınlar, Umursama',
                effectSummary: 'Ücretsiz • Sadakat -15% • Radar +%5',
                outcomeNote:
                    'Kareler magazin sayfalarını süsledi, savcılık dikkat kesildi.',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -15.0,
                radarDelta: 0.05,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_nazli_04',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Köşe Yazarının İsimsiz İhbarı',
            description:
                '"Etkili bir köşe yazarı yarınki yazısında paravan mülklerinden söz edecek. İstersen yazıyı yayından kaldırtayım."',
            options: const [
              AdvisorDilemmaOption(
                id: 'kill_column',
                label: 'Reklam Anlaşmasıyla Yazıyı Durdur',
                effectSummary: '-950 TL • Sadakat +15% • Radar -%3',
                outcomeNote:
                    'Yazı baskıdan çekildi; gazete yönetimiyle dostluk kuruldu.',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -950.0,
                loyaltyDelta: 15.0,
                radarDelta: -0.03,
              ),
              AdvisorDilemmaOption(
                id: 'dig_dirt',
                label: 'Yazarın Kirli Dosyasını Çıkar',
                effectSummary: '-300 TL • +1 Şantaj Dosyası • Radar +%2',
                outcomeNote:
                    'Yazar sessizce geri adım attı, eline yeni dosya geçti (+1 Dosya).',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -300.0,
                loyaltyDelta: 8.0,
                radarDelta: 0.02,
                intelFilesDelta: 1,
              ),
              AdvisorDilemmaOption(
                id: 'ignore_column',
                label: 'Müdahale Etme',
                effectSummary: 'Ücretsiz • Sadakat -14% • Radar +%4',
                outcomeNote:
                    'Köşe yazısı büyük ses getirdi (Radar +%4).',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -14.0,
                radarDelta: 0.04,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_nazli_05',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Canlı Yayın Kumpası & Sponsorluk',
            description:
                '"Prime-time ekonomi programında rakiplerin seni hedef alacak. Sponsor olup moderatörü yanımıza çekebiliriz."',
            options: const [
              AdvisorDilemmaOption(
                id: 'sponsor_show',
                label: 'Gizli Sponsor Ol & Yönlendir',
                effectSummary: '-1.000 TL • Ağ +%3 • Sadakat +18% • Radar -%2',
                outcomeNote:
                    'Yayın tam tersine döndü; piyasa ve cemiyet senden yana (+Ağ %3).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1000.0,
                networkDelta: 0.03,
                loyaltyDelta: 18.0,
                radarDelta: -0.02,
              ),
              AdvisorDilemmaOption(
                id: 'leak_rival_tv',
                label: 'Canlı Yayına Kuzgun Dosyası Yolla',
                effectSummary: '-400 TL • Ağ +%2 • Radar +%3',
                outcomeNote:
                    'Stüdyoda büyük tartışma koptu; Kuzgun Ailesi köşeye sıkıştı.',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -400.0,
                networkDelta: 0.02,
                loyaltyDelta: 10.0,
                radarDelta: 0.03,
              ),
              AdvisorDilemmaOption(
                id: 'skip_tv',
                label: 'Bütçe Ayırma',
                effectSummary: 'Ücretsiz • Sadakat -16% • Radar +%3',
                outcomeNote:
                    'Programda aleyhine ağır iddialar konuşuldu (Radar +%3).',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -16.0,
                radarDelta: 0.03,
              ),
            ],
          ),
        ];

      case AdvisorRole.legalMole:
        return [
          AdvisorDilemmaEvent(
            id: 'dilemma_savci_01',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Adliye İçi İhbar & Dosya Tehlikesi',
            description:
                '"Bakanlık müfettişleri eski dosyaları yeniden açtı; adliye içindeki bağlantım mercek altında. Acil müdahale şart."',
            options: const [
              AdvisorDilemmaOption(
                id: 'cover_tracks',
                label: 'Hukuk Kalkanını Finanse Et',
                effectSummary: '-1.800 TL • Sadakat +22% • Radar -%5',
                outcomeNote:
                    'Müfettiş dosyası rafa kaldırıldı, adliye hattı temizlendi.',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1800.0,
                loyaltyDelta: 22.0,
                radarDelta: -0.05,
              ),
              AdvisorDilemmaOption(
                id: 'leak_rival',
                label: 'Soruşturmayı Kuzgunlara Yönlendir',
                effectSummary: '-600 TL • Sadakat +10% • +1 Şantaj Dosyası • Radar +%2',
                outcomeNote:
                    'Adliye ekibi odağını Kuzgun Ailesi\'ne çevirdi (+1 Dosya).',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -600.0,
                loyaltyDelta: 10.0,
                radarDelta: 0.02,
                intelFilesDelta: 1,
              ),
              AdvisorDilemmaOption(
                id: 'step_back',
                label: 'Geri Çekil & Destek Verme',
                effectSummary: 'Ücretsiz • Sadakat -25% • Radar +%6',
                outcomeNote:
                    'Köstebeğin yalnız bırakıldığını düşünüyor; savcılık radarı yükseldi.',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -25.0,
                radarDelta: 0.06,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_savci_02',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Eski Meslektaşından Tanıklık Baskısı',
            description:
                '"Eski çalışma arkadaşım benimle görüşmek istiyor; dosyanı kapatmak yerine ifadeye çağırabilirler."',
            options: const [
              AdvisorDilemmaOption(
                id: 'settle_quietly',
                label: 'Emeklilik Vakfına Bağış Yap',
                effectSummary: '-1.200 TL • Sadakat +20% • Radar -%4',
                outcomeNote:
                    'Görüşme dostane kapandı; ifade celbi rafa kalktı (Radar -%4).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1200.0,
                loyaltyDelta: 20.0,
                radarDelta: -0.04,
              ),
              AdvisorDilemmaOption(
                id: 'flip_witness',
                label: 'Karşı Delil Sun & Masayı Çevir',
                effectSummary: '-500 TL • Ağ +%2 • Sadakat +12% • Radar +%2',
                outcomeNote:
                    'Adliye koridorlarında saygınlığın arttı (+Ağ %2).',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -500.0,
                networkDelta: 0.02,
                loyaltyDelta: 12.0,
                radarDelta: 0.02,
              ),
              AdvisorDilemmaOption(
                id: 'ignore_summons',
                label: 'Kendi Başının Çaresine Bak De',
                effectSummary: 'Ücretsiz • Sadakat -22% • Radar +%5',
                outcomeNote:
                    'Tarık büyük baskı altında kaldı, sadakati sarsıldı (-%22).',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -22.0,
                radarDelta: 0.05,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_savci_03',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Telefon Dinleme Kararı Sızıntısı',
            description:
                '"Gece yarısı nöbetçi hakimlikten teknik takip listesi sızdı; iki hattın dinlemeye alınmak üzere!"',
            options: const [
              AdvisorDilemmaOption(
                id: 'replace_lines',
                label: 'Tüm Şifreli Hatları Yenile',
                effectSummary: '-1.000 TL • Sadakat +16% • Radar -%5',
                outcomeNote:
                    'Dinleme cihazları boşa düştü; temiz hatlara geçildi (Radar -%5).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1000.0,
                loyaltyDelta: 16.0,
                radarDelta: -0.05,
              ),
              AdvisorDilemmaOption(
                id: 'feed_fake_audio',
                label: 'Hattan Sahte İstihbarat Ver',
                effectSummary: '-350 TL • +1 Şantaj Dosyası • Sadakat +10% • Radar +%1',
                outcomeNote:
                    'Teknik takip Kuzgun deposuna yönlendi, eline dosya geçti (+1 Dosya)!',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -350.0,
                loyaltyDelta: 10.0,
                radarDelta: 0.01,
                intelFilesDelta: 1,
              ),
              AdvisorDilemmaOption(
                id: 'do_nothing_wire',
                label: 'Masraf Etme, Dikkatli Konuşuruz',
                effectSummary: 'Ücretsiz • Sadakat -18% • Radar +%6',
                outcomeNote:
                    'Kayıtlardan biri savcılık dosyasına eklendi (Radar +%6).',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -18.0,
                radarDelta: 0.06,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_savci_04',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Mali Şube Arama Emri Fısıltısı',
            description:
                '"Emniyetteki kaynağım uyardı: Yarın sabah depolarından birine ön inceleme ekibi çıkabilir."',
            options: const [
              AdvisorDilemmaOption(
                id: 'clear_depot',
                label: 'Gece Ekibiyle Depoyu Boşalt',
                effectSummary: '-900 TL • Sadakat +18% • Radar -%4',
                outcomeNote:
                    'Sabah gelen ekip bomboş ve tertemiz bir depo buldu (Radar -%4).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -900.0,
                loyaltyDelta: 18.0,
                radarDelta: -0.04,
              ),
              AdvisorDilemmaOption(
                id: 'bribe_clerk',
                label: 'Evrakta Adres Hatası Yaptır',
                effectSummary: '-600 TL • Ağ +%2 • Sadakat +10% • Radar -%2',
                outcomeNote:
                    'Arama emri usul hatasından iptal edildi (+Ağ %2).',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -600.0,
                networkDelta: 0.02,
                loyaltyDelta: 10.0,
                radarDelta: -0.02,
              ),
              AdvisorDilemmaOption(
                id: 'risk_raid',
                label: 'Şansını Dene',
                effectSummary: 'Ücretsiz • Sadakat -20% • Radar +%5',
                outcomeNote:
                    'İnceleme ekibi eksik fatura tutanağı tuttu (Radar +%5).',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -20.0,
                radarDelta: 0.05,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_savci_05',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Kuzgun Avukat Ordusuyla Pazarlık',
            description:
                '"Kuzgun Ailesi\'nin baş avukatı elindeki bir şikâyeti geri çekmek için tazminat veya bilgi istiyor."',
            options: const [
              AdvisorDilemmaOption(
                id: 'settle_lawyers',
                label: 'Sulh Bedelini Öde & Kapat',
                effectSummary: '-1.300 TL • Sadakat +18% • Radar -%3',
                outcomeNote:
                    'Şikâyet dosyası mahkemeye ulaşmadan kapandı.',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1300.0,
                loyaltyDelta: 18.0,
                radarDelta: -0.03,
              ),
              AdvisorDilemmaOption(
                id: 'countersue',
                label: 'Karşı Dava Aç & Masayı Dağıt',
                effectSummary: '-450 TL • Ağ +%2 • +1 Şantaj Dosyası • Radar +%3',
                outcomeNote:
                    'Kuzgun avukatları kendi müvekkillerinin açığını ele verdi (+1 Dosya)!',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -450.0,
                networkDelta: 0.02,
                loyaltyDelta: 12.0,
                radarDelta: 0.03,
                intelFilesDelta: 1,
              ),
              AdvisorDilemmaOption(
                id: 'ignore_suit',
                label: 'Umursama',
                effectSummary: 'Ücretsiz • Sadakat -18% • Radar +%4',
                outcomeNote:
                    'Dava süreci uzadı, radar baskısı arttı.',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -18.0,
                radarDelta: 0.04,
              ),
            ],
          ),
        ];

      case AdvisorRole.logisticsChief:
        return [
          AdvisorDilemmaEvent(
            id: 'dilemma_murat_01',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Limanda Gizli Rüşvet Pazarlığı',
            description:
                '"Rakip bir lojistik patronu sevkiyat rotalarını satmam için nakit teklif etti. Liman ekibi senin ne diyeceğini bekliyor."',
            options: const [
              AdvisorDilemmaOption(
                id: 'pay_crew',
                label: 'Kaptan ve Ekibine Prim Dağıt',
                effectSummary: '-1.100 TL • Sadakat +24% • Ağ +%1',
                outcomeNote:
                    'Kaptan Murat ve ekibi teklifi elinin tersiyle itti (Sadakat +24%).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1100.0,
                loyaltyDelta: 24.0,
                networkDelta: 0.01,
              ),
              AdvisorDilemmaOption(
                id: 'ambush_rival',
                label: 'Rakipleri Limanda Kıstır (Karşı Hamle)',
                effectSummary: '+600 TL Ganimet • Sadakat +12% • Radar +%4',
                outcomeNote:
                    'Kaptan Murat rakiplerin sevkiyatına el koydu (+600 TL).',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: 600.0,
                loyaltyDelta: 12.0,
                radarDelta: 0.04,
              ),
              AdvisorDilemmaOption(
                id: 'ignore_murat',
                label: 'Prim Verme, Sert Uyarı Gönder',
                effectSummary: 'Ücretsiz • Sadakat -20% • Radar +%3',
                outcomeNote:
                    'Limanda memnuniyetsizlik arttı; Murat\'ın sadakati düştü (-%20).',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -20.0,
                radarDelta: 0.03,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_murat_02',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Gümrükte Takılan Konteyner Krizi',
            description:
                '"Üç konteyner kırmızı hatta düştü patron! Ya gümrük müşavirine özel ödeme yaparız ya da malı gece kaçırırız."',
            options: const [
              AdvisorDilemmaOption(
                id: 'pay_customs',
                label: 'Resmi Evrak & Müşavirle Çöz',
                effectSummary: '-950 TL • Sadakat +18% • Radar -%3',
                outcomeNote:
                    'Konteynerler tereyağından kıl çeker gibi limandan çıktı (Radar -%3).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -950.0,
                loyaltyDelta: 18.0,
                radarDelta: -0.03,
              ),
              AdvisorDilemmaOption(
                id: 'night_extract',
                label: 'Gece Operasyonuyla Çek (+Kâr)',
                effectSummary: '+1.100 TL • Sadakat +10% • Radar +%5',
                outcomeNote:
                    'Mal başarıyla çekildi (+1.100 TL) ama liman kameraları alarm verdi.',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: 1100.0,
                loyaltyDelta: 10.0,
                radarDelta: 0.05,
              ),
              AdvisorDilemmaOption(
                id: 'abandon_cargo',
                label: 'Konteynerleri Terk Et',
                effectSummary: 'Ücretsiz • Sadakat -22% • Radar -%1',
                outcomeNote:
                    'Liman ekibi büyük zarara kızdı; Murat\'ın güveni sarsıldı.',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -22.0,
                radarDelta: -0.01,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_murat_03',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Sendika Grevi & Rıhtım Baskısı',
            description:
                '"Liman işçileri vardiya artışı istiyor; Kuzgun ajanları işçileri kışkırtıyor. Hızlı karar vermezsek mülk gelirleri aksar."',
            options: const [
              AdvisorDilemmaOption(
                id: 'raise_workers',
                label: 'İşçilere Prim Ver & Sendikayı Kazan',
                effectSummary: '-1.000 TL • Sadakat +20% • Ağ +%2 • Radar -%2',
                outcomeNote:
                    'Rıhtım işçileri arkanda durdu, Kuzgun ajanları kovuldu (+Ağ %2).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1000.0,
                loyaltyDelta: 20.0,
                networkDelta: 0.02,
                radarDelta: -0.02,
              ),
              AdvisorDilemmaOption(
                id: 'expose_agitators',
                label: 'Kışkırtıcıları Yakala & Konuştur',
                effectSummary: '-300 TL • +1 Şantaj Dosyası • Sadakat +10% • Radar +%3',
                outcomeNote:
                    'Kuzgun ajanlarının üzerinden gizli talimat çıktı (+1 Dosya)!',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: -300.0,
                loyaltyDelta: 10.0,
                radarDelta: 0.03,
                intelFilesDelta: 1,
              ),
              AdvisorDilemmaOption(
                id: 'force_shift',
                label: 'Zorla Çalıştır',
                effectSummary: 'Ücretsiz • Sadakat -24% • Radar +%4',
                outcomeNote:
                    'Limanda gerginlik tırmandı; Murat sert tavrına tepkili.',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -24.0,
                radarDelta: 0.04,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_murat_04',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Gece Konvoyuna Pusu İhbarı',
            description:
                '"Anadolu yakasındaki depoya giden tırlarımıza pusu kurulacağı bilgisini aldım. Koruma eskortu mu çıkaralım?"',
            options: const [
              AdvisorDilemmaOption(
                id: 'hire_escort',
                label: 'Silahlı Eskort Gönder',
                effectSummary: '-850 TL • Sadakat +18% • Radar +%1',
                outcomeNote:
                    'Konvoy tek çizik almadan depoya ulaştı (Sadakat +18%).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -850.0,
                loyaltyDelta: 18.0,
                radarDelta: 0.01,
              ),
              AdvisorDilemmaOption(
                id: 'decoy_truck',
                label: 'Yem Tır Gönder & Karşı Pusu Kur',
                effectSummary: '+900 TL • Ağ +%2 • Sadakat +14% • Radar +%4',
                outcomeNote:
                    'Saldırganlar tuzağa düştü, araçlarına el konuldu (+900 TL)!',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: 900.0,
                networkDelta: 0.02,
                loyaltyDelta: 14.0,
                radarDelta: 0.04,
              ),
              AdvisorDilemmaOption(
                id: 'risk_convoy',
                label: 'Eskortsuz Devam Et',
                effectSummary: '-500 TL Zarar • Sadakat -18%',
                outcomeNote:
                    'Konvoyun bir kısmı yağmalandı; Murat sinirli (-500 TL).',
                accentColor: Color(0xFFFF6B6B),
                balanceDelta: -500.0,
                loyaltyDelta: -18.0,
              ),
            ],
          ),
          AdvisorDilemmaEvent(
            id: 'dilemma_murat_05',
            advisorId: adv.id,
            advisorName: adv.name,
            advisorRoleTitle: adv.roleTitle,
            imagePath: adv.imagePath,
            accentColor: adv.accentColor,
            fallbackIcon: adv.icon,
            headline: 'Rakip Armatörün Gemi Kaçırma Girişimi',
            description:
                '"Boğaz\'da demirli küçük kargo gemimize rakip armatör el koymaya çalışıyor. Hukukla mı yoksa liman gücüyle mi çözelim?"',
            options: const [
              AdvisorDilemmaOption(
                id: 'buy_berth',
                label: 'Liman Başkanlığıyla Resmi Çöz',
                effectSummary: '-1.100 TL • Sadakat +18% • Radar -%3',
                outcomeNote:
                    'Liman başkanlığı gemiyi koruma altına aldı (Radar -%3).',
                accentColor: Color(0xFF4ADE80),
                balanceDelta: -1100.0,
                loyaltyDelta: 18.0,
                radarDelta: -0.03,
              ),
              AdvisorDilemmaOption(
                id: 'seize_back',
                label: 'Murat\'ın Ekibiyle Gemiyi Geri Al',
                effectSummary: '+800 TL • Ağ +%2 • Sadakat +16% • Radar +%4',
                outcomeNote:
                    'Kaptan Murat gemiyi ve rakip yükünü geri aldı (+800 TL)!',
                accentColor: Color(0xFFD4AF37),
                balanceDelta: 800.0,
                networkDelta: 0.02,
                loyaltyDelta: 16.0,
                radarDelta: 0.04,
              ),
              AdvisorDilemmaOption(
                id: 'yield_berth',
                label: 'Geri Adım At',
                effectSummary: 'Ücretsiz • Sadakat -22% • Ağ -%1',
                outcomeNote:
                    'Rıhtımda prestij kaybı yaşandı; Murat\'ın morali çöktü.',
                accentColor: Color(0xFFFF6B6B),
                loyaltyDelta: -22.0,
                networkDelta: -0.01,
              ),
            ],
          ),
        ];
    }
  }
}
