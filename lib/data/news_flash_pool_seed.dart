import 'dart:math';
import '../core/utils/money_formatter.dart';
import '../services/content_pool_service.dart';
import '../services/localization_service.dart';
import '../widgets/news_flash_dialog.dart';

class _NamedTextTemplate {
  final String id;
  final String text;
  const _NamedTextTemplate(this.id, this.text);
}

/// "GÖLGE HAVADİS" özel baskıları için 24 dinamik ana manşet ve
/// Ekonomi / Siyaset / Yeraltı alt haber havuzları.
class NewsFlashPoolSeed {
  static NewsFlashData buildEdition({
    required int week,
    required double balance,
    required double radar,
    required String cycleTitle,
    required String leadAssetName,
    required double leadAssetPrice,
    required double leadAssetChangePercent,
    required int weeksUntilElection,
    required int philanthropyScore,
    required bool hasActivePoliticsTerm,
    required bool didWinPoliticsTerm,
    required String rivalMoveTitle,
    required bool isRivalHostile,
    required bool cycleShifted,
    required bool isInPrison,
    required String difficultyLabel,
    required ContentPoolService poolService,
    required Random random,
  }) {
    final en = LocalizationService.instance.isEnglish;
    final radarPct = (radar * 100).round();
    final cashStr = MoneyFormatter.formatTl(balance);
    final priceStr = MoneyFormatter.formatTl(leadAssetPrice);
    final changeSign = leadAssetChangePercent >= 0 ? '+' : '';
    final changeStr =
        '$changeSign${leadAssetChangePercent.toStringAsFixed(1)}%';
    final isMajor = isInPrison || cycleShifted || isRivalHostile || radar >= 0.75;

    // 1. Ana Manşet (24+ dinamik şablon, cooldown: 10 hafta)
    final headlinePool = <_NamedTextTemplate>[
      if (isInPrison)
        _NamedTextTemplate(
          'nf_h_prison_1',
          en
              ? 'DAWN RAID SHOCKS ISTANBUL: SHADOW BOSS BEHIND BARS IN WEEK $week!'
              : 'ŞAFAK BASKINI ŞEHRİ SARSTI: GÖLGE PATRON $week. HAFTADA CEZAEVİNDE!',
        ),
      if (cycleShifted)
        _NamedTextTemplate(
          'nf_h_cycle_1',
          en
              ? 'ECONOMIC SHIFT: ${cycleTitle.toUpperCase()} RESHAPES THE MARKET!'
              : 'EKONOMİK İKLİM DEĞİŞTİ: ${cycleTitle.toUpperCase()} DÖNEMİ BAŞLADI!',
        ),
      if (isRivalHostile)
        _NamedTextTemplate(
          'nf_h_rival_1',
          en
              ? 'KUZGUN FAMILY STRIKES: "$rivalMoveTitle" SHAKES THE STREETS!'
              : 'KUZGUN AİLESİ HAREKETE GEÇTİ: "$rivalMoveTitle" PİYASAYI SARSTI!',
        ),
      _NamedTextTemplate(
        'nf_h_01',
        en
            ? 'WEEK $week SPECIAL: CAPITAL SURGES AS $leadAssetName MOVES $changeStr'
            : '$week. HAFTA ÖZEL: $leadAssetName $changeStr OYNADI, SERMAYE TEDİRGİN!',
      ),
      _NamedTextTemplate(
        'nf_h_02',
        en
            ? 'SECRET CAPITAL IN THE BOSPHORUS: WHO CONTROLS $cashStr IN LIQUID CASH?'
            : 'BOĞAZ\'DA GİZLİ SERMAYE: $cashStr LİKİT GÜCÜN ARKASINDA KİM VAR?',
      ),
      _NamedTextTemplate(
        'nf_h_03',
        en
            ? 'MUNICIPAL BALLOT COUNTDOWN: ONLY $weeksUntilElection WEEKS TO THE VOTE!'
            : 'BELEDİYE SEÇİMİNE $weeksUntilElection HAFTA KALA KULİSLER KAYNIYOR!',
      ),
      _NamedTextTemplate(
        'nf_h_04',
        en
            ? 'FINANCIAL CRIMES UNIT AT $radarPct% ALERT ACROSS ISTANBUL DISTRICTS'
            : 'MALİ ŞUBE ALARMI %$radarPct SEVİYESİNDE: İLÇELERDE SESSİZ DENETİM!',
      ),
      _NamedTextTemplate(
        'nf_h_05',
        en
            ? 'PORT & CUSTOMS WHISPERS: NIGHT SHIPMENTS REDRAW TRADE ROUTES'
            : 'LİMAN VE GÜMRÜK KULİSİ: GECE SEVKİYATLARI TİCARET DENGESİNİ BOZDU!',
      ),
      _NamedTextTemplate(
        'nf_h_06',
        en
            ? 'TEXTILE & CONSTRUCTION MOGULS CLASH BEHIND CLOSED DOORS'
            : 'TEKSTİL VE İNŞAAT BARONLARI KAPALI KAPILAR ARDINDA KARŞI KARŞIYA!',
      ),
      _NamedTextTemplate(
        'nf_h_07',
        en
            ? 'SHADOW COUNCIL RUMORS: NEW ALLIANCES FORMING IN WEEK $week'
            : '$week. HAFTADA GÖLGE MECLİSİ SÖYLENTİSİ: YENİ İTTİFAKLAR KURULUYOR!',
      ),
      _NamedTextTemplate(
        'nf_h_08',
        en
            ? 'BLACK MARKET VOLATILITY SPIKES UNDER ${cycleTitle.toUpperCase()} PRESSURE'
            : '${cycleTitle.toUpperCase()} BASKISI ALTINDA KARA BORSA HAREKETLENDİ!',
      ),
      _NamedTextTemplate(
        'nf_h_09',
        en
            ? 'MYSTERIOUS PHILANTHROPIST REACHES $philanthropyScore/100 PUBLIC PRAISE'
            : 'GİZEMLİ HAYIRSEVER HALKIN GÜNDEMİNDE: İTİBAR $philanthropyScore/100!',
      ),
      _NamedTextTemplate(
        'nf_h_10',
        en
            ? 'BANKS TIGHTEN CREDIT LINES AS OFFSHORE TRANSFERS HIT RECORD HIGHS'
            : 'OFFSHORE TRANSFERLER REKOR KIRARKEN BANKALAR KREDİ MUSLUĞUNU KISTI!',
      ),
      _NamedTextTemplate(
        'nf_h_11',
        en
            ? 'INSIDER LEAK ROCKS STOCK EXCHANGE: $leadAssetName AT $priceStr'
            : 'BORSADA SIZINTI ŞOKU: $leadAssetName $priceStr SEVİYESİNDE!',
      ),
      _NamedTextTemplate(
        'nf_h_12',
        en
            ? 'UNDERGROUND TRUCE OR WAR? STREETS WATCH KUZGUN MOVES IN WEEK $week'
            : 'YERALTINDA SESSİZ FIRTINA: SOKAKLAR $week. HAFTADA KUZGUN\'U İZLİYOR!',
      ),
      _NamedTextTemplate(
        'nf_h_13',
        en
            ? 'HIGH SOCIETY GALA WHISPERS: SECRET DEALS SEALED OVER CHAMPAGNE'
            : 'CEMİYET GALASINDA GİZLİ PAZARLIK: İHALELER KULİSTE DAĞITILDI!',
      ),
      _NamedTextTemplate(
        'nf_h_14',
        en
            ? 'PROSECUTORS REOPEN ARCHIVED DOSSIERS AS RADAR HITS $radarPct%'
            : 'SAVCILIK ARŞİVLERİ AÇILDI: DEVLET RADARI %$radarPct SINIRINDA!',
      ),
      _NamedTextTemplate(
        'nf_h_15',
        en
            ? 'SHADOW AUCTION RUMORS: RARE COLLECTIBLES CHANGE HANDS IN THE DARK'
            : 'GÖLGE MÜZAYEDE SÖYLENTİSİ: NADİR PARÇALAR KARANLIKTA EL DEĞİŞTİRDİ!',
      ),
      _NamedTextTemplate(
        'nf_h_16',
        en
            ? 'MAYORAL CANDIDATES COURT SILENT DONORS ($weeksUntilElection WKS LEFT)'
            : 'BAŞKAN ADAYLARI GÖLGE FON PEŞİNDE (SEÇİME $weeksUntilElection HAFTA)!',
      ),
      _NamedTextTemplate(
        'nf_h_17',
        en
            ? 'LOGISTICS CORRIDOR BOOM: WAREHOUSES & PORTS OPERATING AT FULL CAPACITY'
            : 'LOJİSTİK KORİDORUNDA PATLAMA: DEPOLAR VE LİMANLAR TAM KAPASİTE!',
      ),
      _NamedTextTemplate(
        'nf_h_18',
        en
            ? 'MIDNIGHT PRESS LEAK: WHO IS FUNDING THE NEW DISTRICT EMPIRES?'
            : 'GECE YARISI BASIN SIZINTISI: YENİ BÖLGE İMPARATORLUĞUNU KİM FONLUYOR?',
      ),
      _NamedTextTemplate(
        'nf_h_19',
        en
            ? 'EXCHANGE RATE TURBULENCE TESTS INVESTORS DURING ${cycleTitle.toUpperCase()}'
            : '${cycleTitle.toUpperCase()} DÖNEMİNDE DÖVİZ VE EMTİA SERT DALGALANIYOR!',
      ),
      _NamedTextTemplate(
        'nf_h_20',
        en
            ? 'PUBLIC TENDERS UNDER SCRUTINY AS BIG PLAYERS ENTER THE ARENA'
            : 'BÜYÜK KAMU İHALELERİ MERCEK ALTINDA: DEV KONSORSİYUMLAR SAHNEDE!',
      ),
      _NamedTextTemplate(
        'nf_h_21',
        en
            ? 'WEEK $week STREET PULSE: LOYALTY IS PRICELESS IN A $difficultyLabel CITY'
            : '$week. HAFTA SOKAK NABZI: $difficultyLabel ŞEHİRDE SADAKAT HER ŞEYDİR!',
      ),
    ];

    // 2. Ekonomi & Piyasa Alt Haber Havuzu (10 dinamik şablon)
    final econPool = <_NamedTextTemplate>[
      _NamedTextTemplate(
        'nf_e_01',
        en
            ? '$cycleTitle climate: $leadAssetName shifted $changeStr ($priceStr). Liquidity stands at $cashStr.'
            : '$cycleTitle iklimi sürüyor: $leadAssetName $changeStr oynadı ($priceStr). Kasa nakdi: $cashStr.',
      ),
      _NamedTextTemplate(
        'nf_e_02',
        en
            ? 'Brokers eye $leadAssetName ($priceStr) closely while bank deposit rates adapt to $cycleTitle.'
            : 'Aracı kurumlar $leadAssetName ($priceStr) hareketini izliyor; banka faizleri $cycleTitle dönemine göre dengelendi.',
      ),
      _NamedTextTemplate(
        'nf_e_03',
        en
            ? 'Port cargo and textile wholesalers reported sharp margin swings ($changeStr on $leadAssetName).'
            : 'Liman ve tekstil toptancıları kâr marjlarında sert oynama bildirdi ($leadAssetName: $changeStr).',
      ),
      _NamedTextTemplate(
        'nf_e_04',
        en
            ? 'Underground traders moved fresh capital into $leadAssetName at $priceStr this week.'
            : 'Yeraltı tüccarları bu hafta $priceStr seviyesinden $leadAssetName tarafına sıcak para kaydırdı.',
      ),
      _NamedTextTemplate(
        'nf_e_05',
        en
            ? 'Construction funds and gold bars remain top shields against $cycleTitle volatility.'
            : '$cycleTitle dalgalanmasına karşı inşaat fonu ve külçe altın güvenli liman olarak öne çıkıyor.',
      ),
      _NamedTextTemplate(
        'nf_e_06',
        en
            ? 'Black market premiums widened as $leadAssetName posted $changeStr in week $week.'
            : '$week. haftada $leadAssetName $changeStr yapınca kara borsa makası yeniden açıldı.',
      ),
      _NamedTextTemplate(
        'nf_e_07',
        en
            ? 'Front businesses boosted cash laundering flow while treasury bonds drew quiet demand.'
            : 'Paravan işletmelerde nakit akışı hızlanırken devlet tahvillerine sessiz talep oluştu.',
      ),
      _NamedTextTemplate(
        'nf_e_08',
        en
            ? 'Analysts warn of sudden profit-taking in $leadAssetName ($priceStr) next week.'
            : 'Analistler gelecek hafta $leadAssetName ($priceStr) tarafında ani kâr realizasyonu bekliyor.',
      ),
    ];

    // 3. Siyaset & Belediye Alt Haber Havuzu (8 dinamik şablon)
    final polPool = <_NamedTextTemplate>[
      _NamedTextTemplate(
        'nf_p_01',
        hasActivePoliticsTerm
            ? (en
                ? 'City council term (${didWinPoliticsTerm ? "Allied" : "Hostile"}) shapes permits • Philanthropy: $philanthropyScore/100.'
                : 'Belediye dönemi (${didWinPoliticsTerm ? "Müttefik" : "Baskıcı"}) ruhsatlara yön veriyor • İtibar: $philanthropyScore/100.')
            : (en
                ? '$weeksUntilElection weeks left to municipal ballot • Public philanthropy score: $philanthropyScore/100.'
                : 'Belediye seçimine $weeksUntilElection hafta kaldı • Kamu hayırseverlik puanı: $philanthropyScore/100.'),
      ),
      _NamedTextTemplate(
        'nf_p_02',
        en
            ? 'District mayors praise local scholarships and civic donations ($philanthropyScore/100).'
            : 'İlçe belediyeleri öğrenci burslarını ve hayır eserlerini övüyor (İtibar: $philanthropyScore/100).',
      ),
      _NamedTextTemplate(
        'nf_p_03',
        en
            ? 'Zoning boards meet behind closed doors ahead of the week ${week + weeksUntilElection} ballot.'
            : 'İmar komisyonları ${week + weeksUntilElection}. hafta seçimi öncesi kapalı oturumda toplandı.',
      ),
      _NamedTextTemplate(
        'nf_p_04',
        en
            ? 'Lobbyists whisper that foundation backing reduces municipal audit pressure across districts.'
            : 'Lobiciler, vakıf desteği yüksek iş insanlarının belediye denetimlerinden rahat geçtiğini konuşuyor.',
      ),
      _NamedTextTemplate(
        'nf_p_05',
        en
            ? 'Rival donors increased campaign spending with $weeksUntilElection weeks remaining.'
            : 'Seçime $weeksUntilElection hafta kala rakip finansörler seçim fonlarını büyüttü.',
      ),
      _NamedTextTemplate(
        'nf_p_06',
        en
            ? 'City hall inspectors targeted unlicensed depots while compliant fronts gained permits.'
            : 'Zabıta ekipleri ruhsatsız depolara odaklanırken belediye ilişkisi güçlü mülkler avantaj sağladı.',
      ),
    ];

    // 4. Yeraltı & Kriz Alt Haber Havuzu (8 dinamik şablon)
    final ugPool = <_NamedTextTemplate>[
      _NamedTextTemplate(
        'nf_u_01',
        en
            ? '$rivalMoveTitle • State Radar: $radarPct% • Mode: $difficultyLabel.'
            : '$rivalMoveTitle • Devlet Radarı: %$radarPct • Zorluk: $difficultyLabel.',
      ),
      _NamedTextTemplate(
        'nf_u_02',
        en
            ? 'Street informants report $radarPct% police surveillance; keep blackmail files ready.'
            : 'Sokak muhbirleri emniyet takibinin %$radarPct olduğunu bildirdi; şantaj dosyalarını hazır tut.',
      ),
      _NamedTextTemplate(
        'nf_u_03',
        en
            ? 'Kuzgun Family lieutenants were spotted near the docks ($rivalMoveTitle).'
            : 'Kuzgun Ailesi adamları rıhtım çevresinde görüldü ($rivalMoveTitle).',
      ),
      _NamedTextTemplate(
        'nf_u_04',
        en
            ? 'Encrypted phone lines buzzed all night; advisors warn against letting loyalty drop below 30%.'
            : 'Şifreli hatlar bütün gece susmadı; kurmaylar sadakatin %30 altına inmemesi konusunda uyarıyor.',
      ),
      _NamedTextTemplate(
        'nf_u_05',
        en
            ? 'Cyber intelligence units intercepted rumors of a surprise audit (Radar: $radarPct%).'
            : 'Siber istihbarat ekipleri ani bir denetim söylentisi yakaladı (Radar: %$radarPct).',
      ),
      _NamedTextTemplate(
        'nf_u_06',
        en
            ? 'Underground brokers rate the current city tension as $difficultyLabel in week $week.'
            : '$week. haftada yeraltı arabulucuları şehirdeki gerilimi "$difficultyLabel" seviyesinde ölçüyor.',
      ),
    ];

    // Kritik olay varsa (cezaevi/döngü/rakip) o şablonu önceliklendir; değilse cooldown havuzundan seç
    final pickedHeadline = isInPrison
        ? headlinePool.first
        : (poolService.pickFresh(
              pool: headlinePool,
              idOf: (t) => t.id,
              currentWeek: week,
              random: random,
              cooldownWeeks: 10,
            ) ??
            headlinePool.first);

    final pickedEcon = poolService.pickFresh(
          pool: econPool,
          idOf: (t) => t.id,
          currentWeek: week,
          random: random,
          cooldownWeeks: 8,
        ) ??
        econPool.first;

    final pickedPol = poolService.pickFresh(
          pool: polPool,
          idOf: (t) => t.id,
          currentWeek: week,
          random: random,
          cooldownWeeks: 8,
        ) ??
        polPool.first;

    final pickedUg = poolService.pickFresh(
          pool: ugPool,
          idOf: (t) => t.id,
          currentWeek: week,
          random: random,
          cooldownWeeks: 8,
        ) ??
        ugPool.first;

    return NewsFlashData(
      week: week,
      editionTag: isMajor
          ? (en ? 'BREAKING NEWS' : 'SON DAKİKA')
          : (en ? 'SPECIAL EDITION' : 'ÖZEL BASKI'),
      mainHeadline: pickedHeadline.text,
      economyBullet: pickedEcon.text,
      politicsBullet: pickedPol.text,
      undergroundBullet: pickedUg.text,
    );
  }
}
