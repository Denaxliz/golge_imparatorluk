import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'advisor_model.dart';

/// Bir kurmay ikilemindeki oyuncu karar seçeneği.
class AdvisorDilemmaOption {
  final String id;
  final String label;
  final String effectSummary;
  final String outcomeNote;
  final Color accentColor;
  final double balanceDelta;
  final double loyaltyDelta;
  final double radarDelta;
  final double networkDelta;
  final int intelFilesDelta;

  const AdvisorDilemmaOption({
    required this.id,
    required this.label,
    required this.effectSummary,
    required this.outcomeNote,
    required this.accentColor,
    this.balanceDelta = 0.0,
    this.loyaltyDelta = 0.0,
    this.radarDelta = 0.0,
    this.networkDelta = 0.0,
    this.intelFilesDelta = 0,
  });
}

/// 4 Gölge Kurmayı için hafta atlamada tetiklenebilen kişisel ihanet / sadakat olayı.
class AdvisorDilemmaEvent {
  final String id;
  final String advisorId;
  final String advisorName;
  final String advisorRoleTitle;
  final String imagePath;
  final Color accentColor;
  final IconData fallbackIcon;
  final String headline;
  final String description;
  final List<AdvisorDilemmaOption> options;

  const AdvisorDilemmaEvent({
    required this.id,
    required this.advisorId,
    required this.advisorName,
    required this.advisorRoleTitle,
    required this.imagePath,
    required this.accentColor,
    required this.fallbackIcon,
    required this.headline,
    required this.description,
    required this.options,
  });
}

/// 4 çekirdek kurmayın (`serdar_ozturk`, `nazli_karahan`, `savci_emre`, `kaptan_murat`)
/// kişisel ikilem ve ihanet/sadakat kriz havuzu.
class AdvisorDilemmaCatalog {
  static AdvisorDilemmaEvent? pickWeeklyDilemma({
    required List<AdvisorModel> advisors,
    required int week,
    required Random random,
    required double triggerChance,
  }) {
    final hired = advisors.where((a) => a.isHired).toList();
    if (hired.isEmpty || week < 3) return null;

    // Düşük sadakatli kurmay varsa tetiklenme ihtimali ciddi artar.
    final lowLoyaltyAdvisors = hired.where((a) => a.loyalty < 55).toList();
    final effectiveChance =
        lowLoyaltyAdvisors.isNotEmpty ? (triggerChance + 0.25).clamp(0.0, 0.85) : triggerChance;
    if (random.nextDouble() > effectiveChance) return null;

    final target = lowLoyaltyAdvisors.isNotEmpty
        ? lowLoyaltyAdvisors[random.nextInt(lowLoyaltyAdvisors.length)]
        : hired[random.nextInt(hired.length)];

    return buildForAdvisor(target);
  }

  static AdvisorDilemmaEvent buildForAdvisor(AdvisorModel adv) {
    switch (adv.role) {
      case AdvisorRole.accountant:
        return AdvisorDilemmaEvent(
          id: 'dilemma_serdar',
          advisorId: adv.id,
          advisorName: adv.name,
          advisorRoleTitle: adv.roleTitle,
          imagePath: adv.imagePath,
          accentColor: adv.accentColor,
          fallbackIcon: adv.icon,
          headline: 'Bilanço Sızıntısı & Çift Maaş Teklifi',
          description:
              'Kuzgun Ailesi\'nin avukatları Serdar Öztürk\'e gizli offshore hesaplarını sızdırması karşılığında yüksek rüşvet teklif etti. Serdar senin hamleni bekliyor.',
          options: const [
            AdvisorDilemmaOption(
              id: 'pay_hush',
              label: 'Özel İkramiye Ver & Dosyayı Kilitle',
              effectSummary: '-1.200 TL • Sadakat +22% • Radar -%2',
              outcomeNote:
                  'Serdar Öztürk teklifi reddedip kayıtları şifreledi (Sadakat +22%).',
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
                  'Serdar Kuzgunlara sahte defter verip arabulucuyu deşifre etti (+1 Şantaj Dosyası)!',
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
                  'Serdar kendini güvensiz hissetti; bir fatura örneği dışarı sızdı (Sadakat -22%).',
              accentColor: Color(0xFFFF6B6B),
              loyaltyDelta: -22.0,
              radarDelta: 0.04,
            ),
          ],
        );

      case AdvisorRole.mediaMogul:
        return AdvisorDilemmaEvent(
          id: 'dilemma_nazli',
          advisorId: adv.id,
          advisorName: adv.name,
          advisorRoleTitle: adv.roleTitle,
          imagePath: adv.imagePath,
          accentColor: adv.accentColor,
          fallbackIcon: adv.icon,
          headline: 'Gece Bülteni Şantajı',
          description:
              'Rakip bir medya grubu, Nazlı Karahan\'ın eski bir ses kaydını ele geçirip senin aleyhine manşet atması için tehdit ediyor.',
          options: const [
            AdvisorDilemmaOption(
              id: 'buy_silence',
              label: 'Kaydı Satın Al & Sustur',
              effectSummary: '-1.500 TL • Sadakat +20% • Radar -%3',
              outcomeNote:
                  'Kayıt yayınlanmadan imha edildi; Nazlı Karahan sana minnettar (Sadakat +20%).',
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
                  'Nazlı rakip yayın yönetmenini skandalla düşürdü (Ağ +%2, Sadakat +12%).',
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
                  'Yayın krizi büyüdü ve Nazlı\'nın sana güveni ağır darbe aldı (Sadakat -24%).',
              accentColor: Color(0xFFFF6B6B),
              loyaltyDelta: -24.0,
              radarDelta: 0.05,
            ),
          ],
        );

      case AdvisorRole.legalMole:
        return AdvisorDilemmaEvent(
          id: 'dilemma_savci',
          advisorId: adv.id,
          advisorName: adv.name,
          advisorRoleTitle: adv.roleTitle,
          imagePath: adv.imagePath,
          accentColor: adv.accentColor,
          fallbackIcon: adv.icon,
          headline: 'Adliye İçi İhbar & Dosya Tehlikesi',
          description:
              'Bakanlık müfettişleri eski dosyaları yeniden açtı; hukuk köstebeğinin bağlantıları mercek altında. Acil müdahale istiyor.',
          options: const [
            AdvisorDilemmaOption(
              id: 'cover_tracks',
              label: 'Hukuk Kalkanını Finanse Et',
              effectSummary: '-1.800 TL • Sadakat +22% • Radar -%5',
              outcomeNote:
                  'Müfettiş dosyası rafa kaldırıldı, adliye hattı tamamen temizlendi (Radar -%5).',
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
                  'Adliye ekibi odağını Kuzgun Ailesi\'ne çevirdi ve eline yeni dosya geçti (+1 Dosya).',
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
                  'Köstebeğin yalnız bırakıldığını düşünüyor; savcılık radarı yükseldi (Radar +%6).',
              accentColor: Color(0xFFFF6B6B),
              loyaltyDelta: -25.0,
              radarDelta: 0.06,
            ),
          ],
        );

      case AdvisorRole.logisticsChief:
        return AdvisorDilemmaEvent(
          id: 'dilemma_murat',
          advisorId: adv.id,
          advisorName: adv.name,
          advisorRoleTitle: adv.roleTitle,
          imagePath: adv.imagePath,
          accentColor: adv.accentColor,
          fallbackIcon: adv.icon,
          headline: 'Limanda Gizli Rüşvet Pazarlığı',
          description:
              'Rakip bir lojistik patronu, Kaptan Murat\'a sevkiyat rotalarını vermesi karşılığında nakit teklif etti. Liman işçileri arasında söylenti var.',
          options: const [
            AdvisorDilemmaOption(
              id: 'pay_crew',
              label: 'Kaptan ve Ekibine Prim Dağıt',
              effectSummary: '-1.100 TL • Sadakat +24% • Ağ +%1',
              outcomeNote:
                  'Kaptan Murat ve liman ekibi teklifi elinin tersiyle itti (Sadakat +24%).',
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
                  'Kaptan Murat rakiplerin sevkiyatına el koydu (+600 TL, Sadakat +12%).',
              accentColor: Color(0xFFD4AF37),
              balanceDelta: 600.0,
              loyaltyDelta: 12.0,
              radarDelta: 0.04,
            ),
            AdvisorDilemmaOption(
              id: 'ignore_murat',
              label: 'Prim Verme, Uyarı Gönder',
              effectSummary: 'Ücretsiz • Sadakat -20% • Radar +%3',
              outcomeNote:
                  'Limanda memnuniyetsizlik arttı; Kaptan Murat\'ın sadakati düştü (Sadakat -20%).',
              accentColor: Color(0xFFFF6B6B),
              loyaltyDelta: -20.0,
              radarDelta: 0.03,
            ),
          ],
        );
    }
  }
}
