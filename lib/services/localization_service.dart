import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Desteklenen uygulama dilleri (varsayılan: Türkçe).
enum AppLanguage {
  tr,
  en,
}

extension AppLanguageExtension on AppLanguage {
  String get code => this == AppLanguage.en ? 'en' : 'tr';
  String get label => this == AppLanguage.en ? 'EN' : 'TR';

  static AppLanguage fromCode(String? code) {
    return code == 'en' ? AppLanguage.en : AppLanguage.tr;
  }
}

/// Hafif, sözlük tabanlı TR / EN çoklu dil yöneticisi.
/// Seçilen dili SharedPreferences üzerinde kalıcı olarak saklar.
class LocalizationService extends ChangeNotifier {
  static const String _langPrefKey = 'golge_imparatorluk_language_v1';

  static final LocalizationService instance = LocalizationService._();

  LocalizationService._();

  AppLanguage _language = AppLanguage.tr;

  AppLanguage get language => _language;
  bool get isEnglish => _language == AppLanguage.en;

  /// Haftalık birim kısaltması ("/hf" veya "/wk").
  String get perWeekSuffix => isEnglish ? '/wk' : '/hf';

  /// Para + haftalık birim kısaltması ("TL/hf" veya "TL/wk").
  String get tlPerWeekUnit => isEnglish ? 'TL/wk' : 'TL/hf';

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _language = AppLanguageExtension.fromCode(prefs.getString(_langPrefKey));
      notifyListeners();
    } catch (_) {
      _language = AppLanguage.tr;
    }
  }

  Future<void> setLanguage(AppLanguage lang) async {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_langPrefKey, lang.code);
    } catch (_) {}
  }

  /// Sözlükten aktif dile göre metni döner; anahtar yoksa anahtarın kendisini döner.
  String t(String key) {
    final map = _language == AppLanguage.en ? _en : _tr;
    return map[key] ?? _tr[key] ?? key;
  }

  /// `{param}` yer tutucularını değiştirerek parametreli çeviri döner.
  String tf(String key, Map<String, String> params) {
    var result = t(key);
    params.forEach((k, v) {
      result = result.replaceAll('{$k}', v);
    });
    return result;
  }

  /// Emtia/varlık ID'sine göre borsa şeridinde (Ticker) gösterilecek yerelleştirilmiş sembolü döner.
  String tickerSymbolForAsset(String assetId, String fallbackSymbol) {
    final key = 'ticker_sym_$assetId';
    final map = _language == AppLanguage.en ? _en : _tr;
    return map[key] ?? fallbackSymbol;
  }

  static const Map<String, String> _tr = {
    // Uygulama & Ana Menü
    'app_title': 'GÖLGE İMPARATORLUK',
    'create_identity': 'Kimliğini Oluştur',
    'identity_subtitle':
        'Resmi kayıtlarda sıradan biri, yeraltında ise yeni bir isim.',
    'start_game': 'OYUNA BAŞLA',
    'save_profile': 'PROFİLİ KAYDET',
    'profile_and_life': 'OYUNCU PROFİLİ & YAŞAM',
    'tab_identity_archive': 'Kimlik & Arşiv',
    'tab_life_relations': 'Yaşam & İlişkiler',
    'setup_os_badge': 'v2.7 GÖLGE OS',
    'setup_secure_link': 'GÜVENLİ BAĞLANTI',
    'setup_subtitle':
        'YENİ İMPARATORLUK KURULUMU • Yeraltı Dünyasına İlk Adım',
    'setup_identity_dossier': 'KİMLİK & DOSYA',
    'setup_identity_sub': 'Gizli profil & biyometrik kayıtlar',
    'setup_backup_icon': 'Yedek Simge',
    'setup_identity_info': 'KİMLİK BİLGİLERİ',
    'setup_choose_scenario': 'BAŞLANGIÇ SENARYOSU SEÇ',
    'setup_choose_mode': 'ZORLUK / OYUN MODU SEÇ',
    'setup_stat_cash': 'Nakit',
    'setup_stat_network': 'Ağ',
    'setup_stat_radar': 'Radar',
    'setup_stat_debt_risk': 'Borç / Risk',

    // Profil Form & Bölümleri
    'field_full_name_label': 'Ad Soyad (Resmi Kimlik)',
    'field_full_name_hint': 'Örn: Ahmet Yılmaz',
    'field_codename_label': 'Takma Ad / Kod Adı (Yeraltı)',
    'field_codename_hint': 'Örn: KARA ŞAHİN',
    'profile_screen_title': 'Oyuncu Profili',
    'profile_backup_avatar': 'Yedek Simge Avatarı Seç',
    'profile_prestige_label': 'Prestij: {val} P',
    'profile_economy_btn': 'EKONOMİ & VARLIK ANALİZİ (GRAFİKLER)',
    'profile_philanthropy_btn': 'HAYIRSEVERLİK & VAKIF (İTİBAR: {score}/100)',
    'profile_rank_header': 'GÜNCEL RÜTBE / UNVAN',
    'profile_rank_tier': 'Kademe {tier}/5',
    'profile_active_perks': 'AKTİF RÜTBE YETENEKLERİ',
    'profile_alignment_header': 'SEÇİLEN YOL • DİNAMİK UNVAN',
    'profile_dark_count': 'Karanlık: {count}',
    'profile_clean_count': 'Temiz: {count}',
    'profile_new_game_btn': 'YENİ OYUN / MOD DEĞİŞTİR ({mode})',
    'profile_new_game_title': 'Yeni Oyun Başlat',
    'profile_cancel': 'Vazgeç',
    'profile_reset_start': 'Sıfırla & Başla',

    // Alt Gezinme Menüsü
    'nav_map': 'Harita',
    'nav_market': 'Piyasa',
    'nav_network': 'Ağ',
    'nav_crisis': 'Kriz',
    'nav_profile': 'Profil',

    // Üst Durum Paneli (HUD) & Borsa Şeridi
    'hud_week_short': 'HF',
    'hud_ap_short': 'AP',
    'hud_next_week': 'HAFTA ATLA >>',
    'hud_bank': 'BANKA',
    'hud_debt': 'BORÇ',
    'hud_dirty': 'İzli',
    'hud_radar': 'RADAR',
    'hud_market': 'PİYASA',
    'hud_network': 'AĞ',
    'hud_loyalty': 'SADAKAT',
    'ticker_market': 'BORSA',
    'ticker_analysis': 'ANALİZ',
    'ticker_sym_usd_100': 'DOLAR',
    'ticker_sym_eur_100': 'EURO',
    'ticker_sym_gold_kg': 'ALTIN',
    'ticker_sym_shadow_coin_mkt': 'GÖLGE COIN',
    'ticker_sym_port_stock': 'LİMAN',
    'ticker_sym_textile_comm': 'TEKSTİL',
    'ticker_sym_kuzgun_holding': 'KUZGUN',
    'ticker_sym_construction_fund': 'İNŞAAT',
    'ticker_sym_oil_barrel': 'PETROL',
    'ticker_sym_contraband_goods': 'KAÇAK',

    // Ekonomik Döngüler
    'cycle_golden_title': 'Altın Çağ',
    'cycle_golden_short': 'ALTIN ÇAĞ',
    'cycle_golden_effect': 'Mülk gelirleri +%15 • Piyasa hareketli',
    'cycle_recession_title': 'Durgunluk',
    'cycle_recession_short': 'DURGUNLUK',
    'cycle_recession_effect':
        'Mülk gelirleri -%10 • Altın & Döviz güvenli liman',
    'cycle_martial_title': 'Sıkı Yönetim',
    'cycle_martial_short': 'SIKI YÖNETİM',
    'cycle_martial_effect': 'Radar artışı +%20 • Kara Borsa satış kârı +%15',

    // Operasyon / Aktif Hedef Şeridi
    'obj_event_chain': 'OPERASYON ZİNCİRİ: {label} — Karar ver',
    'obj_auction_open': 'GÖLGE MÜZAYEDE AÇIK! Nadir parça için teklif ver',
    'obj_urgent_crisis': 'DİKKAT: Açık kriz dosyası var — Kriz Masasına git',
    'obj_first_steps':
        'Hedef: İlk imparatorluk adımını at (Mülk: {count}/3)',
    'obj_cooling_rel':
        'Uyarı: Cemiyetteki ilişkin soğuyor — Yaşam sekmesine bak',
    'obj_remaining_ap': 'Bu hafta kalan {ap} Aksiyon Puanını değerlendir',
    'obj_grow_wealth':
        'Hedef: Bir sonraki rütbe veya yeni bölge kilidi için servetini büyüt',

    // Rütbe Sistemi
    'rank_0_title': 'Sıradan Vatandaş',
    'rank_0_hint': 'Sonraki: 350 TL/hf gelir veya 1 bölge kontrolü',
    'rank_1_title': 'Mahalle Baronu',
    'rank_1_hint': 'Sonraki: 2.200 TL/hf gelir veya 2 bölge kontrolü',
    'rank_2_title': 'Bölge Ağı',
    'rank_2_hint': 'Sonraki: 7.000 TL/hf gelir veya 4 bölge kontrolü',
    'rank_3_title': 'Gölge Kurul Üyesi',
    'rank_3_hint':
        'Sonraki: 18.000 TL/hf + 5 bölge veya 7 bölge kontrolü',
    'rank_4_title': 'İmparator',
    'rank_4_hint': 'Zirve rütbeye ulaştın — tüm ipler senin elinde.',

    // Dinamik Yol Unvanları (Alignment)
    'align_state_hand': 'Devletin Gizli Eli',
    'align_state_hand_sub':
        'Emniyetle omuz omuza, rakipleri perde arkasından tasfiye eden güç',
    'align_philanthropist': 'Hayırsever Patron',
    'align_philanthropist_sub':
        'Vakıf, burs ve temiz yatırımlarla şehrin saygısını kazanan lider',
    'align_shadow_baron': 'Gölge Baron',
    'align_shadow_baron_sub':
        'Yüksek riskli kaçak hatları ve kara borsayı demir yumrukla yöneten isim',
    'align_double_agent': 'Çift Taraflı Stratejist',
    'align_double_agent_sub':
        'Hem karanlık masada hem devlet koridorlarında dengeli yürüyen akıl',
    'align_clean_investor': 'Temiz Yüzlü Yatırımcı',
    'align_clean_investor_sub':
        'Düşük profilli, yasal kalkanı güçlü yükselen sermaye',
    'align_dark_trader': 'Karanlık Tüccar',
    'align_dark_trader_sub':
        'Kayıt dışı yüksek kâr fırsatlarını değerlendiren cesur oyuncu',
    'align_rising_shadow': 'Gölgedeki Yükselen',
    'align_rising_shadow_sub':
        'Henüz tarafını belli etmemiş, fırsat kollayan gizemli sermaye',

    // Olay Günlüğü / İstihbarat Arşivi
    'log_archive_title': 'İSTİHBARAT ARŞİVİ (SON 15 OLAY)',
    'log_archive_desc':
        'Mülk hamleleri, paravan geçişleri, bölge açılışları, kriz kararları, rakip faaliyetleri ve rütbe yükselişleri.',
    'log_archive_empty':
        'Henüz kaydedilmiş bir istihbarat olayı yok. İlk hamleni yaptığında zaman tüneli burada dolmaya başlayacak.',
    'log_cat_property': 'MÜLK',
    'log_cat_upgrade': 'YÜKSELTME',
    'log_cat_silent': 'PARAVAN',
    'log_cat_region_unlock': 'BÖLGE',
    'log_cat_crisis': 'KRİZ',
    'log_cat_rival': 'RAKİP',
    'log_cat_rank_up': 'RÜTBE',
    'log_cat_economy': 'EKONOMİ',
    'log_cat_lifestyle': 'CEMİYET',
    'log_cat_story': 'HİKÂYE',

    // Dinamik Olay Günlüğü Şablonları
    'ev_prop_bought_title': '{prop} Satın Alındı',
    'ev_prop_bought_detail': '{region} • -{price}',
    'ev_prop_upgraded_title': '{prop} Sv.{level} Oldu',
    'ev_prop_upgraded_detail': 'Maliyet: -{cost} • Yeni gelir: +{income}/hf',
    'ev_prop_silent_title': '{prop} Paravan Modunda',
    'ev_prop_silent_detail': 'Gelir %0 • Haftalık Radar -%3',
    'ev_prop_active_title': '{prop} Aktifleştirildi',
    'ev_prop_active_detail':
        'Haftalık gelir akışı (+{income}/hf) yeniden başladı.',
    'ev_rank_up_title': 'Yeni Rütbe: {rank}',
    'ev_rank_up_detail':
        'Haftalık gelir ({income}) ve bölge kontrolünle {rank} unvanına yükseldin.',
    'ev_region_unlock_title': '{region} Kilidi Açıldı',
    'ev_region_unlock_detail':
        'Gölge Ağın %{net} seviyesine ulaştı; {region} artık operasyonlara açık.',
    'ev_cycle_change_title': 'Yeni Ekonomik Dönem: {cycle}',
    'ev_deposit_open_title': 'Vadeli Mevduat Açıldı ({weeks} Hafta)',
    'ev_deposit_open_detail': '{amount} yatırıldı • Vade Sonu: {total}',
    'ev_deposit_break_title': 'Vadeli Mevduat Erken Bozuldu',
    'ev_deposit_break_detail':
        'Faiz yandı; yalnızca anapara ({amount}) nakde döndü.',
    'ev_deposit_matured_title': 'Vadeli Mevduat Vadesi Doldu ({count})',
    'ev_deposit_matured_detail':
        'Anapara + faiz toplam +{payout} hesabına aktarıldı.',
    'ev_fund_invest_title': 'Fon Yatırımı: {fund}',
    'ev_fund_invest_detail': '+{amount} yatırıldı (Toplam: {total}).',
    'ev_fund_redeem_title': 'Fon Bozumu: {fund}',
    'ev_fund_redeem_detail': '{amount} nakde çevrildi.',
    'ev_loan_taken_title': 'Banka Kredisi Çekildi: {loan}',
    'ev_loan_taken_detail': '+{principal} • Taksit: {weekly}/hf ({weeks} hf)',
    'ev_loan_paid_early_title': 'Kredi Erken Kapatıldı ({loan})',
    'ev_loan_paid_early_detail':
        '{amount} ödendi • Kredi Notu +{boost} ({score}/1000).',
    'ev_loan_default_title': 'Banka Kredi Taksiti Temerrüde Düştü!',
    'ev_loan_default_detail':
        'Kredi Notu {delta} düştü ({score}/1000). Banka avukatları takibe geçti!',
    'ev_offshore_dep_title': 'Offshore Vadeli Aktarımı (4 Hafta)',
    'ev_offshore_fund_title': 'Offshore Fon Aktarımı (Gayrimenkul)',
    'ev_public_work_title': 'Kamu Eseri Yaptırıldı: {work}',
    'ev_foundation_title': 'Yardım Vakfı Kuruldu',

    // Hayırseverlik & Vakıf Diyaloğu
    'phil_title': 'HAYIRSEVERLİK & VAKIF (TEMİZ YÜZ)',
    'phil_balance': 'Bakiye: {balance}',
    'phil_score_label': 'KAMUOYU İTİBARI / TEMİZ YÜZ PUANI',
    'phil_weekly_radar': 'Haftalık Radar: -%{val}',
    'phil_scholarship_pill': 'Burs: {count} ({cost}/hf)',
    'phil_foundation_active_pill': 'Vakıf: +%45 Aklama',
    'phil_foundation_none_pill': 'Vakıf: Yok',
    'phil_foundation_title': 'Yardım Vakfı Kur (Resmi Çatı)',
    'phil_foundation_desc':
        'Mali Müşavir & Banka üzerinden yasal para aklama kapasitesini +%45 büyütür, aklama komisyonunu %1.5 düşürür, anında +20 İtibar ve her hafta +1 İtibar sağlar.',
    'phil_foundation_btn': 'Vakfı Kur • {cost}',
    'phil_active_badge': 'AKTİF ✓',
    'phil_scholarship_title': 'Öğrenci Bursu Programı',
    'phil_scholarship_desc':
        'Her burs haftalık {each} keser; karşılığında her hafta Genel Sadakat (+%{loyalty}/hf) ve İtibar (+{rep}/hf) kazandırır.',
    'phil_scholarship_dec': 'Burs Azalt',
    'phil_scholarship_inc': '+1 Burs Ekle',
    'phil_works_header': 'KALICI KAMU ESERLERİ (RADAR KALKANI & İTİBAR)',
    'phil_work_built': 'YAPTIRILDI • Kalıcı kamuoyu koruması aktif',
    'phil_work_build_btn': 'Yaptır • {cost}',
    'phil_rep_pill': 'İtibar +{val}',
    'phil_radar_red_pill': 'Radar Artışı -%{val}',
    'phil_radar_drop_pill': 'Haftalık Radar -%{val}',
    'phil_rank_5': 'Toplumun Gözbebeği',
    'phil_rank_4': 'Büyük Vakıf Hamisi',
    'phil_rank_3': 'Şehrin Hayırseveri',
    'phil_rank_2': 'Yardımsever İş İnsanı',
    'phil_rank_1': 'Gölgede Kalan İsim',
    'work_library_title': 'Halk Kütüphanesi & Etüt Merkezi',
    'work_library_sub':
        'Gençlere ücretsiz çalışma alanı • Basında güçlü olumlu algı',
    'work_mosque_title': 'Tarihi Cami & Aşevi Restorasyonu',
    'work_mosque_sub':
        'Mahallede her gün sıcak yemek • Yerel otoritelerin saygısını kazanır',
    'work_school_title': 'Meslek Lisesi & Spor Kompleksi',
    'work_school_sub':
        'Şehir çapında prestijli eğitim bağışı • Devlet nezdinde temiz yüz',

    // Belediye & Siyaset Masası
    'muni_header': 'BELEDİYE & YEREL YÖNETİM',
    'muni_desc':
        '%50+: İmar & Ruhsat +%15 gelir • %75+: +%20 gelir, Denetim Kalkanı ve İhalelerde -%10.',
    'muni_status_shield': 'İMAR +%20 • DENETİM KALKANI',
    'muni_status_zoning': 'İMAR & RUHSAT +%15',
    'muni_status_standard': 'STANDART BELEDİYE',
    'politics_badge': 'SİYASET MASASI',
    'politics_weeks_left': 'SEÇİME {weeks} HF',
    'politics_title': 'Gölge Seçim Fonu',
    'politics_subtitle':
        'Her 8 haftada bir sandık • İktidarı perde arkasından belirle',
    'politics_win_term': 'AKTİF İKTİDAR BONUSU ({weeks} hf kaldı)',
    'politics_loss_term': 'SEÇİM KAYBI BASKISI ({weeks} hf kaldı)',
    'politics_intro':
        'Gölgede kalarak bir adayı gizlice fonla. Her fonlama kazanma şansını ve açık bölgelerdeki Belediye İlişkini (+%12) artırır:',
    'sidebar_title': 'BÖLGE & EKONOMİ ÖZETİ',
    'sidebar_chart': 'Grafik',
    'sidebar_locked': 'KİLİTLİ',

    // Banka Merkezi
    'bank_title': 'GÖLGE BANKA • FİNANS MERKEZİ',
    'bank_cash': 'Nakit: {cash}',
    'bank_dirty': 'İzli: {dirty}',
    'bank_credit_score': 'Kredi Notu: {score}/1000 ({grade})',
    'bank_cycle': 'Dönem: {cycle}',
    'bank_deposit_chip': 'Vadeli: {amount}',
    'bank_fund_chip': 'Fon: {amount}',
    'bank_tab_deposit': 'Vadeli',
    'bank_tab_funds': 'Fonlar',
    'bank_tab_loans': 'Kredi',
    'bank_tab_offshore': 'Offshore',
    'bank_select_deposit_amount': 'VADELİ TUTAR SEÇ',
    'bank_active_deposits': 'AKTİF VADELİ HESAPLARIN',
    'bank_open_deposit': 'Vadeli Aç ({amount})',
    'bank_break_early': 'Erken Boz (Faiz Yanar)',
    'bank_weeks_left': '{rem}/{total} hf kaldı',
    'bank_maturity_total': 'Vade Sonu: {total}',
    'bank_invest_title': 'YATIRIM FONLARI & TAHVİLLER',
    'bank_invest_cycle_hint':
        'Getiriler ekonomik döngüye (Altın Çağ / Durgunluk / Sıkı Yönetim) göre haftalık dalgalanır.',
    'bank_invest_btn': 'Yatır {amount}',
    'bank_redeem_btn': 'Boz ({amount})',
    'bank_limit_header': 'KREDİ LİMİTİ & TEMİNAT',
    'bank_collateral_none': 'Teminatsız (Standart Faiz)',
    'bank_collateral_hint': 'Mülk teminatı faizi -%4 düşürür',
    'bank_active_loans': 'AKTİF KREDİLERİN',
    'bank_early_payoff': 'ERKEN KAPAT • {amount}',
    'bank_insufficient_payoff': 'Erken Kapatma İçin Bakiye Yetersiz',
    'bank_take_loan_btn': 'Kredi Çek ({amount})',
    'bank_limit_insufficient': 'Kredi Limiti Yetersiz',
    'bank_offshore_title': 'OFFSHORE & YASAL AKLAMA HATTI',
    'bank_offshore_desc':
        'Kara Borsa ve karanlık operasyonlardan gelen İzli Parayı düşük komisyonla doğrudan Offshore Vadeli Mevduata veya Gayrimenkul Fonuna aktararak temiz sermayeye dönüştür.',
    'bank_offshore_to_dep': '4 Haftalık Offshore Vadeliye Aktar ({amount})',
    'bank_offshore_no_dirty': 'Aktarılacak İzli Para Yok (Min 100 TL)',
    'bank_offshore_to_fund': 'Gayrimenkul Fonuna Aktar ({amount})',
    'bank_offshore_no_fund': 'Gayrimenkul Fonu İçin İzli Para Gerekli',
    'bank_grade_aaa': 'AAA • ELİT',
    'bank_grade_ap': 'A+ • GÜVENİLİR',
    'bank_grade_b': 'B • STANDART',
    'bank_grade_c': 'C • RİSKLİ',
    'bank_grade_d': 'D • KARA LİSTE',
    'bank_term_2': '2 Hafta (Kısa Vade)',
    'bank_term_4': '4 Hafta (Standart)',
    'bank_term_8': '8 Hafta (Yüksek Faiz)',
    'bank_est_maturity': 'Vade Sonu Tahmini: {total} (+{interest} faiz)',
    'bank_open_deposit_btn': 'Vadeli Hesap Aç • {amount}',
    'bank_insufficient_balance': 'Yetersiz Bakiye',

    // Harita & Bölge Özeti
    'map_muni_relation': 'Belediye İlişkisi: %{pct}',
    'map_muni_relation_label': 'Belediye İlişkisi',
    'map_control_pct': 'KONTROL: %{pct}',
    'map_under_control': 'KONTROL ALTINDA',
    'map_net_required': 'AĞ %{pct} GEREKLİ',
    'map_properties_count': 'Mülk: {owned} / {total}',
    'map_synergy_short': '+%{pct} Sinerji',
    'map_synergy_banner': 'SİNERJİ: {title} (+%{pct} Gelir)',
    'map_weekly_cashflow': 'HAFTALIK NAKİT AKIŞI',
    'map_income': 'Gelir',
    'map_expense': 'Gider',
    'map_net': 'Net',
    'map_quick_access': 'HIZLI ERİŞİM',
    'map_counter_op': 'Karşı Op',
    'map_prop_owned_badge': 'SENİN',
    'map_prop_front_badge': 'PARAVAN / SESSİZ',
    'map_prop_efficiency': 'Verimlilik %{pct}',
    'map_prop_efficiency_front': 'Verimlilik %0 (Paravan)',
    'map_prop_radar_drop': 'Radar -%3/hf',
    'map_prop_net_line': 'Net {amount}/hf',
    'map_prop_rev_zero': 'Ciro: 0 TL',
    'map_prop_rev_line': 'Ciro +{amount}/hf',
    'map_prop_upkeep_line': 'Bakım -{amount}',
    'map_prop_net_gain': 'Ağ +{pct}%',
    'map_prop_lv_net_gain': 'Sv.{lv}: Ağ +{pct}%',
    'map_prop_activate': 'Aktif Et',
    'map_prop_silence': 'Sessize Al',
    'map_prop_upgrade_btn': 'Yükselt Sv.{lv} • {cost}',
    'map_prop_max_lv': 'MAKSİMUM (Sv.3)',
    'map_prop_lv_badge': 'Sv.{lv}',

    // Oyun Modları & Sıralı Açılım / VIP Kilidi
    'mode_standard_title': 'Standart',
    'mode_standard_short': 'STANDART',
    'mode_standard_desc':
        'Dengeli başlangıç, standart radar artışı ve klasik zafer hedefi.',
    'mode_hard_title': 'Karanlık / Zor',
    'mode_hard_short': 'ZOR',
    'mode_hard_desc':
        'Daha hızlı radar artışı, daha sert krizler ve agresif Kuzgun Ailesi.',
    'mode_endless_title': 'Sonsuz Mod',
    'mode_endless_short': 'SONSUZ',
    'mode_endless_desc':
        'Klasik zafer bitişi olmadan rekor kırmaya odaklı hayatta kalma.',
    'mode_sandbox_title': 'Sınırsız Bütçe / Sandbox',
    'mode_sandbox_short': 'SANDBOX',
    'mode_sandbox_desc':
        '10.000.000 TL başlangıç sermayesi ve düşük radar ile özgürce imparatorluk kur.',
    'mode_lock_hard': 'Kilitli • 1 Zafer veya VIP',
    'mode_lock_endless': 'Kilitli • 3 Başarım, Zor 12. Hf veya VIP',
    'mode_lock_sandbox': 'Kilitli • VIP Özel',
    'mode_lock_modal_title': 'MOD KİLİTLİ',
    'mode_lock_hard_detail':
        'Karanlık / Zor modunu açmak için en az 1 oyun kazan (Mevcut: {wins}/1) veya VIP / Destekçi Paketini aktifleştir.',
    'mode_lock_endless_detail':
        'Sonsuz Modu açmak için en az 3 başarım tamamla ({ach}/3), Karanlık/Zor modda 12. haftaya ulaş (Rekor: Hf {wk}/12) veya VIP ol.',
    'mode_lock_sandbox_detail':
        'Sınırsız Bütçe / Sandbox modu yalnızca VIP / Destekçi üyelerimize özeldir. VIP aktifleştirerek tüm modları anında açabilirsin.',
    'mode_lock_vip_btn': 'VIP / Destekçi Paketini Aç',

    // Mobil Bottom Sheet, Çipler & Ağ Modülleri
    'map_btn_properties': 'Mülkler ({owned}/{total})',
    'map_btn_municipality': 'Belediye (%{pct})',
    'map_sheet_properties_title': '{region} • Mülkler',
    'map_sheet_municipality_title': '{region} • Belediye & Yerel Yönetim',
    'map_pin_tap_hint': 'Bölge seçildi • Mülkler için butona veya pine tekrar dokun',
    'map_muni_perk_50': '%50+ İmar & Ruhsat: Mülk gelirlerine +%15 bonus',
    'map_muni_perk_75': '%75+ Denetim Kalkanı: Gelir +%20, Kriz -%25, İhale -%10',
    'map_muni_how_to': 'Hayırseverlik (Okul/Burs/Vakıf) ve Siyaset Masası desteğiyle yükselir.',
    'net_title': 'GÖLGE MECLİSİ & AĞ',
    'net_mod_advisors': 'Kurmaylar',
    'net_mod_politics': 'Siyaset & Belediye',
    'net_mod_foundation': 'Vakıf & Hayırseverlik',
    'net_mod_sabotage': 'Sabotaj',
    'net_mod_sabotage_sub': 'Karanlık Op',
    'net_mod_counter_op': 'Karşı Op',
    'net_mod_security': 'Güvenlik & Emniyet',
    'net_mod_contacts': 'Gölge Meclisi • Bağlantılar',
    'net_mod_contacts_sub': 'Resmi, Yeraltı ve Kodoman kişilerini yönet',
    'net_status_ready': 'Hazır',
    'net_status_done': 'Tamam ✓',
    'net_security_sheet_title': 'GÜVENLİK & EMNİYET',
    'net_stat_recruited': 'BAĞLI KİŞİ',
    'net_stat_upkeep': 'HAFTALIK PAY',
    'net_stat_loyalty': 'ORT. SADAKAT',
    'net_stat_intel': 'ŞANTAJ',
    'net_filter_all': 'Tümü',
    'net_filter_official': 'Resmi',
    'net_filter_underground': 'Yeraltı',
    'net_filter_boss': 'Kodoman',
    'news_chip_badge': 'SON DAKİKA',
    'news_sheet_title': 'SON DAKİKA & İSTİHBARAT BÜLTENİ',
    'news_sheet_sub': 'Hafta {week} • Şehirde ve piyasada öne çıkan gelişmeler',
    'onb_chip_detail': 'Detay',
    'onb_sheet_dismiss': 'Rehberi Kapat',

    // Gölge Telefon
    'phone_app_messages': 'Mesajlar',
    'phone_app_contacts': 'Rehber',
    'phone_app_calls': 'Aramalar',
    'phone_app_market': 'Borsa',
    'phone_app_analysis': 'Analiz',
    'phone_app_auction': 'Müzayede',
    'phone_app_politics': 'Siyaset',
    'phone_app_tenders': 'İhaleler',
    'phone_app_sabotage': 'Sabotaj',
    'phone_badge_open': 'AÇIK',
    'phone_os_week': 'HAFTA {week} • GÖLGE OS v2.7',
    'phone_encrypted_line': 'Uçtan Uca Şifreli Hat • İz Bırakmaz',
    'phone_status_dialing': 'ARANIYOR...',
    'phone_status_ringing': 'ÇALIYOR...',
    'phone_status_incoming': 'GELEN ŞİFRELİ ÇAĞRI...',
    'phone_status_connected': 'KONUŞMA SÜRESİ • {dur}',
    'phone_status_ended': 'ÇAĞRI SONLANDI',
    'phone_hint_dialing': 'Uçtan uca şifreli hat kuruluyor...',
    'phone_hint_ringing': 'Karşı tarafın hattı çalıyor...',
    'phone_btn_mute': 'Sessiz',
    'phone_btn_speaker': 'Hoparlör',
    'phone_btn_hangup': 'Kapat',
    'phone_btn_decline': 'Reddet',
    'phone_btn_answer': 'Yanıtla',
    'phone_btn_end_call': 'Aramayı Sonlandır',
    'phone_btn_back_home': 'Ana Ekrana Dön',
    'phone_offer_used': 'Bu hafta bu hattan ek teklif zaten değerlendirildi.',
    'phone_call_ended_default': 'Görüşme sonlandırıldı.',

    // Rehber Şeridi (İlk 3 Hafta)
    'onb_w1_title': '1. HAFTA REHBERİ • İLK ADIM',
    'onb_w1_msg':
        'Haritadan ilk mülkünü alarak düzenli gelir kur veya Ağ > Kurmaylar\'dan bir sağ kol incele.',
    'onb_w1_btn': 'Kurmaylar',
    'onb_w2_title': '2. HAFTA REHBERİ • DENGE',
    'onb_w2_msg':
        'Haritadaki mülk gelirini Piyasa al-sat fırsatları ve Ağ bağlantılarıyla dengele; her hamle AP harcar.',
    'onb_w2_btn': 'Piyasaya Git',
    'onb_w3_title': '3. HAFTA REHBERİ • RADAR & MÜZAYEDE',
    'onb_w3_msg':
        'Radar %100 olursa Cezaevine düşersin! Hafta 4\'te Gölge Müzayede açılacak, Hafta 8\'de Seçim var.',
    'onb_w3_btn': 'Anladım',

    // Market / Borsa Ekranı
    'mkt_badge_official': 'BORSA TERMİNALİ',
    'mkt_badge_black': 'KARA BORSA • İZSİZ',
    'mkt_title_official': 'Gölge Borsa & Emtia Piyasası',
    'mkt_title_black': 'Yeraltı & Kara Borsa Kanalı',
    'mkt_sub_official':
        'Resmi Kur: Daha ucuz ancak her alım kayda geçer (Radar +).',
    'mkt_sub_black':
        '%20 primli ama Devlet Radarını artırmaz; satış geliri İzli Para olur.',
    'mkt_official_rate': 'Resmi Kur',
    'mkt_black_market': 'Kara Borsa',
    'mkt_next_week_tooltip': '1 Hafta İlerle (Fiyatları Güncelle)',
    'mkt_bank': 'Banka',
    'mkt_bank_debt': 'Banka (Borç)',
    'mkt_auction_open': 'Müzayede!',
    'mkt_auction_wait': 'Müzayede ({weeks}hf)',
    'mkt_tenders': 'İhaleler',
    'mkt_charts': 'Grafikler',
    'mkt_portfolio_summary': 'PORTFÖY ÖZETİ • TOPLAM DEĞER',
    'mkt_total_pnl': 'GENEL KÂR / ZARAR',
    'mkt_portfolio_empty': 'Portföy Boş',
    'mkt_cat_Tümü': 'Tümü',
    'mkt_cat_Döviz': 'Döviz',
    'mkt_cat_Değerli Maden': 'Değerli Maden',
    'mkt_cat_Hisse': 'Hisse',
    'mkt_cat_Fon & Emtia': 'Fon & Emtia',
    'mkt_cat_Kripto & Risk': 'Kripto & Risk',
    'mkt_risky_badge': 'RİSKLİ',
    'mkt_owned_avg': 'Elde: {qty} • Ort: {avg}',
    'mkt_sell_1': 'Sat x1',
    'mkt_sell_all': 'Hepsi',
    'mkt_buy_1': 'Al x1',
    'mkt_buy_5': 'Al x5',
    'mkt_buy_max': 'Maks',
    'mkt_buy_max_qty': 'Maks ({qty})',

    // Profil VIP, Prestij, Fotoğraf Slotları & Görevler
    'profile_vip_active': 'VIP / DESTEKÇİ ÜYELİK AKTİF',
    'profile_vip_pack': 'VIP / DESTEKÇİ PAKETİ',
    'profile_vip_active_sub':
        'Tüm ödüller beklemeden anlık • Altın tema çerçevesi aktif',
    'profile_vip_pack_sub':
        'Reklamsız anlık ödüller, VIP rozeti ve altın tema çerçevesi',
    'prestige_0_title': 'Gözden Uzak',
    'prestige_0_sub': 'Henüz magazin kameralarından ve sosyeteden uzaktasın.',
    'prestige_1_title': 'Cemiyetin Yeni Yüzü',
    'prestige_1_sub': 'Seçkin kulislerde adın merakla fısıldanmaya başladı.',
    'prestige_2_title': 'Cemiyet Favorisi',
    'prestige_2_sub': 'En seçkin davetlerin başköşesinde senin adın yazıyor.',
    'prestige_3_title': 'Yeraltı Aristokratı',
    'prestige_3_sub':
        'Hem gölgede hem sosyetede sözü kanun sayılan bir isimsin.',
    'prestige_4_title': 'Şehrin Sahibi',
    'prestige_4_sub': 'Cemiyetin ve gecelerin tartışmasız zirvesindesin.',
    'photo_slots_header': 'PROFİL FOTOĞRAFLARI (3 SLOT)',
    'photo_slots_desc':
        'Yüklenen her fotoğraf incelemeye alınır. Silinen bir slot 24 saat boyunca yeni yüklemeye kilitlenir.',
    'photo_slot_title': '{num}. Slot',
    'photo_empty_slot': 'Boş Slot',
    'photo_upload': 'Yükle',
    'photo_locked': 'Kilitli',
    'photo_delete': 'Sil',
    'photo_label': 'Fotoğraf',
    'photo_delete_title': 'Fotoğrafı Sil',
    'photo_delete_confirm': 'Sil ve Kilitle',
    'ach_header': 'GÖREVLER & BAŞARIMLAR',
    'ach_desc':
        'Kısa ve orta vadeli hedefleri tamamlayarak nakit ve Gölge Ağı ödülleri kazan.',
    'ach_rewards_ready': '{count} ÖDÜL HAZIR',
    'ach_claimed': 'Alındı',
    'ach_claimed_upper': 'ÖDÜL ALINDI',
    'ach_claim_btn': 'Ödülü Al',
    'ach_completed': 'Tamamlandı',
    'ach_reward_line': 'Ödül: +{money} • +Ağ %{net}',
    'ach_first_gold_title': 'İlk Altın Yatırımı',
    'ach_first_gold_desc': 'Piyasadan ilk Gram veya Külçe Altınını satın al.',
    'ach_first_contact_title': 'İlk Gölge Bağlantısı',
    'ach_first_contact_desc': 'Gölge Meclisi\'nden ilk kişiyi ağına bağla.',
    'ach_marmara_100_title': 'Marmara Hâkimi',
    'ach_marmara_100_desc':
        'Marmara bölgesindeki tüm mülkleri alarak %100 kontrol sağla.',
    'ach_first_lv3_title': 'Zirve İşletme (Sv.3)',
    'ach_first_lv3_desc': 'Sahip olduğun bir mülkü Seviye 3\'e yükselt.',
    'ach_low_radar_5w_title': 'Görünmez El',
    'ach_low_radar_5w_desc':
        'Devlet Radarını %20 altında tutarak 5 hafta geçir.',
    'ach_three_regions_title': 'Anadolu\'ya Açılış',
    'ach_three_regions_desc': 'En az 3 farklı bölgede mülk sahibi ol.',

    // Ayarlar
    'settings_title': 'AYARLAR, SES & DİL',
    'settings_subtitle':
        'Ses, ambiyans ve dil tercihleriniz otomatik kaydedilir.',
    'settings_sfx': 'Ses Efektleri',
    'settings_sfx_sub': 'Tıklama, para, kriz alarmı, ihale ve zafer sesleri',
    'settings_music': 'Müzik / Ambiyans',
    'settings_music_sub': 'Arka plan gerilim ve karanlık atmosfer döngüsü',
    'settings_language': 'Uygulama Dili',
    'settings_language_sub': 'Arayüz dilini Türkçe veya İngilizce seçin',

    // Oyun Sonu / İmparatorluk Karnesi
    'end_victory': 'ZAFER',
    'end_game_over': 'OYUN BİTTİ',
    'end_report_card': 'İMPARATORLUK KARNESİ',
    'end_highest_rank': 'Ulaşılan En Yüksek Rütbe',
    'end_peak_income': 'En Yüksek Haftalık Gelir',
    'end_remaining_balance': 'Kalan Bakiye',
    'end_properties_upgrades': 'Mülk & Yükseltme',
    'end_conquered_regions': 'Kontrol Edilen Bölge',
    'end_contacts_crises': 'Bağlanan Kişi & Çözülen Kriz',
    'end_rival_duration': 'Kuzgun Ailesine Karşı Süre',
    'end_select_next_mode': 'YENİ OYUN İÇİN MOD SEÇ',
    'end_restart': 'YENİDEN BAŞLA',
    'dark_mode_conqueror': 'KARANLIK MOD FATİHİ',
    'dark_mode_conqueror_sub':
        'Karanlık / Zor modda tüm engelleri aşarak mutlak zafere ulaştın!',

    // Paylaşım Kartı
    'share_create_btn': 'İMPARATORLUK KARTINI OLUŞTUR (PAYLAŞ)',
    'share_copy_btn': 'PANOYA KOPYALA (ÖZET PAYLAŞ)',
    'share_copied_btn': 'PANOYA KOPYALANDI! PAYLAŞABİLİRSİN',
    'share_total_wealth': 'TOPLAM SERVET',
    'share_week': 'HAFTA',
    'share_regions': 'BÖLGE KONTROLÜ',
    'share_advisors': 'KURMAY EKİBİ',
    'share_prestige': 'PRESTİJ PUANI',
    'share_membership': 'ÜYELİK',
    'close': 'Kapat',
  };

  static const Map<String, String> _en = {
    // App & Main Menu
    'app_title': 'SHADOW EMPIRE',
    'create_identity': 'Create Your Identity',
    'identity_subtitle':
        'An ordinary citizen on paper, a rising shadow name underground.',
    'start_game': 'START GAME',
    'save_profile': 'SAVE PROFILE',
    'profile_and_life': 'PLAYER PROFILE & LIFESTYLE',
    'tab_identity_archive': 'Identity & Archive',
    'tab_life_relations': 'Life & Society',
    'setup_os_badge': 'v2.7 SHADOW OS',
    'setup_secure_link': 'SECURE LINK',
    'setup_subtitle': 'NEW EMPIRE SETUP • First Step Into The Underworld',
    'setup_identity_dossier': 'IDENTITY & DOSSIER',
    'setup_identity_sub': 'Covert profile & biometric records',
    'setup_backup_icon': 'Backup Icon',
    'setup_identity_info': 'IDENTITY DETAILS',
    'setup_choose_scenario': 'SELECT STARTING SCENARIO',
    'setup_choose_mode': 'SELECT DIFFICULTY / GAME MODE',
    'setup_stat_cash': 'Cash',
    'setup_stat_network': 'Network',
    'setup_stat_radar': 'Radar',
    'setup_stat_debt_risk': 'Debt / Risk',

    // Profile Form & Sections
    'field_full_name_label': 'Full Name (Official ID)',
    'field_full_name_hint': 'e.g., Alex Mercer',
    'field_codename_label': 'Alias / Codename (Underground)',
    'field_codename_hint': 'e.g., BLACK HAWK',
    'profile_screen_title': 'Player Profile',
    'profile_backup_avatar': 'Select Backup Icon Avatar',
    'profile_prestige_label': 'Prestige: {val} P',
    'profile_economy_btn': 'ECONOMY & ASSET ANALYTICS (CHARTS)',
    'profile_philanthropy_btn': 'PHILANTHROPY & FOUNDATION (REP: {score}/100)',
    'profile_rank_header': 'CURRENT RANK / TITLE',
    'profile_rank_tier': 'Tier {tier}/5',
    'profile_active_perks': 'ACTIVE RANK PERKS',
    'profile_alignment_header': 'CHOSEN PATH • DYNAMIC TITLE',
    'profile_dark_count': 'Dark: {count}',
    'profile_clean_count': 'Clean: {count}',
    'profile_new_game_btn': 'NEW GAME / SWITCH MODE ({mode})',
    'profile_new_game_title': 'Start New Game',
    'profile_cancel': 'Cancel',
    'profile_reset_start': 'Reset & Start',

    // Bottom Navigation
    'nav_map': 'Map',
    'nav_market': 'Market',
    'nav_network': 'Network',
    'nav_crisis': 'Crisis',
    'nav_profile': 'Profile',

    // Top Status Panel (HUD) & Ticker
    'hud_week_short': 'WK',
    'hud_ap_short': 'AP',
    'hud_next_week': 'NEXT WEEK >>',
    'hud_bank': 'BANK',
    'hud_debt': 'DEBT',
    'hud_dirty': 'Dirty',
    'hud_radar': 'RADAR',
    'hud_market': 'MARKET',
    'hud_network': 'NET',
    'hud_loyalty': 'LOYALTY',
    'ticker_market': 'MARKET',
    'ticker_analysis': 'ANALYTICS',
    'ticker_sym_usd_100': 'USD',
    'ticker_sym_eur_100': 'EUR',
    'ticker_sym_gold_kg': 'GOLD',
    'ticker_sym_shadow_coin_mkt': 'SHADOW COIN',
    'ticker_sym_port_stock': 'PORT',
    'ticker_sym_textile_comm': 'TEXTILE',
    'ticker_sym_kuzgun_holding': 'KUZGUN',
    'ticker_sym_construction_fund': 'CONST.',
    'ticker_sym_oil_barrel': 'OIL',
    'ticker_sym_contraband_goods': 'CONTRABAND',

    // Economic Cycles
    'cycle_golden_title': 'Golden Age',
    'cycle_golden_short': 'GOLDEN AGE',
    'cycle_golden_effect': 'Property income +15% • Active markets',
    'cycle_recession_title': 'Recession',
    'cycle_recession_short': 'RECESSION',
    'cycle_recession_effect':
        'Property income -10% • Gold & FX safe haven',
    'cycle_martial_title': 'Martial Law',
    'cycle_martial_short': 'MARTIAL LAW',
    'cycle_martial_effect': 'Radar gain +20% • Black Market profits +15%',

    // Operation / Active Objective Bar
    'obj_event_chain': 'OPERATION CHAIN: {label} — Make your call',
    'obj_auction_open': 'SHADOW AUCTION OPEN! Place a bid on a rare lot',
    'obj_urgent_crisis': 'ALERT: Open crisis dossier — Go to Crisis Desk',
    'obj_first_steps':
        'Goal: Build your first empire footprint (Properties: {count}/3)',
    'obj_cooling_rel':
        'Warning: Your society relationship is cooling — Check Life tab',
    'obj_remaining_ap': 'Spend your remaining {ap} Action Points this week',
    'obj_grow_wealth':
        'Goal: Grow wealth for your next rank or new region unlock',

    // Rank System
    'rank_0_title': 'Ordinary Citizen',
    'rank_0_hint': 'Next: 350 TL/wk income or 1 controlled region',
    'rank_1_title': 'District Baron',
    'rank_1_hint': 'Next: 2,200 TL/wk income or 2 controlled regions',
    'rank_2_title': 'Regional Network',
    'rank_2_hint': 'Next: 7,000 TL/wk income or 4 controlled regions',
    'rank_3_title': 'Shadow Council Member',
    'rank_3_hint':
        'Next: 18,000 TL/wk + 5 regions or all 7 regions controlled',
    'rank_4_title': 'Emperor',
    'rank_4_hint': 'Top rank achieved — every string is in your hands.',

    // Dynamic Alignment Titles
    'align_state_hand': 'Hidden Hand of State',
    'align_state_hand_sub':
        'Working with law enforcement to dismantle rivals from the shadows',
    'align_philanthropist': 'Philanthropist Patron',
    'align_philanthropist_sub':
        'Respected city leader backed by foundations, scholarships & clean deals',
    'align_shadow_baron': 'Shadow Baron',
    'align_shadow_baron_sub':
        'Ruling high-risk smuggling routes and black markets with an iron fist',
    'align_double_agent': 'Two-Faced Strategist',
    'align_double_agent_sub':
        'Balancing underground power plays with state corridors',
    'align_clean_investor': 'Clean-Faced Investor',
    'align_clean_investor_sub':
        'Low-profile rising capital with strong legal protection',
    'align_dark_trader': 'Dark Trader',
    'align_dark_trader_sub':
        'Bold operator chasing high-profit off-the-books deals',
    'align_rising_shadow': 'Rising Shadow',
    'align_rising_shadow_sub':
        'Mysterious newcomer waiting to choose a permanent side',

    // Event Log / Intelligence Archive
    'log_archive_title': 'INTELLIGENCE ARCHIVE (LAST 15 EVENTS)',
    'log_archive_desc':
        'Property moves, front toggles, region unlocks, crisis calls, rival moves, and rank promotions.',
    'log_archive_empty':
        'No intelligence events recorded yet. Your timeline will fill up after your first move.',
    'log_cat_property': 'PROPERTY',
    'log_cat_upgrade': 'UPGRADE',
    'log_cat_silent': 'FRONT',
    'log_cat_region_unlock': 'REGION',
    'log_cat_crisis': 'CRISIS',
    'log_cat_rival': 'RIVAL',
    'log_cat_rank_up': 'RANK',
    'log_cat_economy': 'ECONOMY',
    'log_cat_lifestyle': 'SOCIETY',
    'log_cat_story': 'STORY',

    // Dynamic Event Log Templates
    'ev_prop_bought_title': 'Acquired {prop}',
    'ev_prop_bought_detail': '{region} • -{price}',
    'ev_prop_upgraded_title': '{prop} Upgraded to Lv.{level}',
    'ev_prop_upgraded_detail': 'Cost: -{cost} • New income: +{income}/wk',
    'ev_prop_silent_title': '{prop} Set to Front Mode',
    'ev_prop_silent_detail': 'Income 0% • Weekly Radar -3%',
    'ev_prop_active_title': '{prop} Reactivated',
    'ev_prop_active_detail':
        'Weekly income stream (+{income}/wk) resumed.',
    'ev_rank_up_title': 'New Rank: {rank}',
    'ev_rank_up_detail':
        'Promoted to {rank} via weekly income ({income}) and regional control.',
    'ev_region_unlock_title': '{region} Unlocked',
    'ev_region_unlock_detail':
        'Shadow Network reached {net}%; {region} is now open for operations.',
    'ev_cycle_change_title': 'New Economic Era: {cycle}',
    'ev_deposit_open_title': 'Term Deposit Opened ({weeks} Wks)',
    'ev_deposit_open_detail': '{amount} deposited • Maturity: {total}',
    'ev_deposit_break_title': 'Term Deposit Broken Early',
    'ev_deposit_break_detail':
        'Interest forfeited; principal ({amount}) returned to cash.',
    'ev_deposit_matured_title': 'Term Deposit Matured ({count})',
    'ev_deposit_matured_detail':
        'Principal + interest (+{payout}) credited to your account.',
    'ev_fund_invest_title': 'Fund Investment: {fund}',
    'ev_fund_invest_detail': '+{amount} invested (Total: {total}).',
    'ev_fund_redeem_title': 'Fund Redeemed: {fund}',
    'ev_fund_redeem_detail': '{amount} converted back to cash.',
    'ev_loan_taken_title': 'Bank Loan Taken: {loan}',
    'ev_loan_taken_detail':
        '+{principal} • Payment: {weekly}/wk ({weeks} wks)',
    'ev_loan_paid_early_title': 'Loan Paid Off Early ({loan})',
    'ev_loan_paid_early_detail':
        '{amount} paid • Credit Score +{boost} ({score}/1000).',
    'ev_loan_default_title': 'Bank Loan Payment Defaulted!',
    'ev_loan_default_detail':
        'Credit Score dropped {delta} ({score}/1000). Bank legal action started!',
    'ev_offshore_dep_title': 'Offshore Deposit Transfer (4 Wks)',
    'ev_offshore_fund_title': 'Offshore Fund Transfer (Real Estate)',
    'ev_public_work_title': 'Public Work Built: {work}',
    'ev_foundation_title': 'Charity Foundation Established',

    // Philanthropy & Foundation Dialog
    'phil_title': 'PHILANTHROPY & FOUNDATION (CLEAN FACE)',
    'phil_balance': 'Balance: {balance}',
    'phil_score_label': 'PUBLIC REPUTATION / CLEAN FACE SCORE',
    'phil_weekly_radar': 'Weekly Radar: -{val}%',
    'phil_scholarship_pill': 'Scholarships: {count} ({cost}/wk)',
    'phil_foundation_active_pill': 'Foundation: +45% Laundering',
    'phil_foundation_none_pill': 'Foundation: None',
    'phil_foundation_title': 'Establish Charity Foundation',
    'phil_foundation_desc':
        'Expands legal laundering capacity by +45% via Accountant & Bank, cuts fee by 1.5%, and grants +20 Reputation instantly plus +1/wk.',
    'phil_foundation_btn': 'Establish Foundation • {cost}',
    'phil_active_badge': 'ACTIVE ✓',
    'phil_scholarship_title': 'Student Scholarship Program',
    'phil_scholarship_desc':
        'Each scholarship costs {each}/wk and grants Global Loyalty (+{loyalty}%/wk) and Reputation (+{rep}/wk).',
    'phil_scholarship_dec': 'Remove -1',
    'phil_scholarship_inc': 'Add +1',
    'phil_works_header': 'PERMANENT PUBLIC WORKS (RADAR SHIELD & REP)',
    'phil_work_built': 'COMPLETED • Permanent public shield active',
    'phil_work_build_btn': 'Build • {cost}',
    'phil_rep_pill': 'Rep +{val}',
    'phil_radar_red_pill': 'Radar Gain -{val}%',
    'phil_radar_drop_pill': 'Weekly Radar -{val}%',
    'phil_rank_5': 'Beloved Civic Icon',
    'phil_rank_4': 'Grand Foundation Patron',
    'phil_rank_3': 'City Philanthropist',
    'phil_rank_2': 'Charitable Businessman',
    'phil_rank_1': 'Shadow Figure',
    'work_library_title': 'Public Library & Study Center',
    'work_library_sub':
        'Free youth learning hub • Strong positive media coverage',
    'work_mosque_title': 'Historic Mosque & Soup Kitchen',
    'work_mosque_sub':
        'Daily hot meals for locals • Earns respect from local authorities',
    'work_school_title': 'Vocational High School & Sports Complex',
    'work_school_sub':
        'City-wide education donation • Clean public image with the state',

    // Municipality & Politics
    'muni_header': 'MUNICIPALITY & LOCAL GOVERNMENT',
    'muni_desc':
        '50%+: Zoning & Permit +15% income • 75%+: +20% income, Audit Shield & -10% Tender costs.',
    'muni_status_shield': 'ZONING +20% • AUDIT SHIELD',
    'muni_status_zoning': 'ZONING & PERMIT +15%',
    'muni_status_standard': 'STANDARD MUNICIPALITY',
    'politics_badge': 'POLITICS TABLE',
    'politics_weeks_left': '{weeks} WK TO ELECTION',
    'politics_title': 'Shadow Election Fund',
    'politics_subtitle':
        'Ballot every 8 weeks • Shape power from behind the curtain',
    'politics_win_term': 'ACTIVE RULING BONUS ({weeks} wk left)',
    'politics_loss_term': 'ELECTION LOSS PRESSURE ({weeks} wk left)',
    'politics_intro':
        'Secretly fund a candidate from the shadows. Each funding boosts win odds and Municipality Relations (+12%) in unlocked regions:',
    'sidebar_title': 'REGION & ECONOMY SUMMARY',
    'sidebar_chart': 'Charts',
    'sidebar_locked': 'LOCKED',

    // Bank Center
    'bank_title': 'SHADOW BANK • FINANCE CENTER',
    'bank_cash': 'Cash: {cash}',
    'bank_dirty': 'Dirty: {dirty}',
    'bank_credit_score': 'Credit Score: {score}/1000 ({grade})',
    'bank_cycle': 'Cycle: {cycle}',
    'bank_deposit_chip': 'Deposits: {amount}',
    'bank_fund_chip': 'Funds: {amount}',
    'bank_tab_deposit': 'Deposits',
    'bank_tab_funds': 'Funds',
    'bank_tab_loans': 'Loans',
    'bank_tab_offshore': 'Offshore',
    'bank_select_deposit_amount': 'SELECT DEPOSIT AMOUNT',
    'bank_active_deposits': 'YOUR ACTIVE TERM DEPOSITS',
    'bank_open_deposit': 'Open Deposit ({amount})',
    'bank_break_early': 'Break Early (Forfeit Interest)',
    'bank_weeks_left': '{rem}/{total} wk left',
    'bank_maturity_total': 'Maturity: {total}',
    'bank_invest_title': 'INVESTMENT FUNDS & BONDS',
    'bank_invest_cycle_hint':
        'Weekly yields fluctuate with the Economic Cycle (Golden Age / Recession / Martial Law).',
    'bank_invest_btn': 'Invest {amount}',
    'bank_redeem_btn': 'Redeem ({amount})',
    'bank_limit_header': 'CREDIT LIMIT & COLLATERAL',
    'bank_collateral_none': 'Unsecured (Standard Rate)',
    'bank_collateral_hint': 'Property collateral lowers interest by -4%',
    'bank_active_loans': 'YOUR ACTIVE LOANS',
    'bank_early_payoff': 'PAY OFF EARLY • {amount}',
    'bank_insufficient_payoff': 'Insufficient Balance for Early Payoff',
    'bank_take_loan_btn': 'Take Loan ({amount})',
    'bank_limit_insufficient': 'Insufficient Credit Limit',
    'bank_offshore_title': 'OFFSHORE & LEGAL LAUNDERING LINE',
    'bank_offshore_desc':
        'Route Dirty Cash from Black Market & dark ops into Offshore Term Deposits or Real Estate Funds at lower commission.',
    'bank_offshore_to_dep': 'Transfer to 4-Wk Offshore Deposit ({amount})',
    'bank_offshore_no_dirty': 'No Dirty Cash Available (Min 100 TL)',
    'bank_offshore_to_fund': 'Transfer to Real Estate Fund ({amount})',
    'bank_offshore_no_fund': 'Dirty Cash Required for Real Estate Fund',
    'bank_grade_aaa': 'AAA • ELITE',
    'bank_grade_ap': 'A+ • RELIABLE',
    'bank_grade_b': 'B • STANDARD',
    'bank_grade_c': 'C • RISKY',
    'bank_grade_d': 'D • BLACKLIST',
    'bank_term_2': '2 Weeks (Short Term)',
    'bank_term_4': '4 Weeks (Standard)',
    'bank_term_8': '8 Weeks (High Yield)',
    'bank_est_maturity': 'Estimated Maturity: {total} (+{interest} interest)',
    'bank_open_deposit_btn': 'Open Term Deposit • {amount}',
    'bank_insufficient_balance': 'Insufficient Balance',

    // Map & Region Summary
    'map_muni_relation': 'Municipality Relation: {pct}%',
    'map_muni_relation_label': 'Municipality Relation',
    'map_control_pct': 'CONTROL: {pct}%',
    'map_under_control': 'UNDER CONTROL',
    'map_net_required': 'NET {pct}% REQUIRED',
    'map_properties_count': 'Properties: {owned} / {total}',
    'map_synergy_short': '+{pct}% Synergy',
    'map_synergy_banner': 'SYNERGY: {title} (+{pct}% Income)',
    'map_weekly_cashflow': 'WEEKLY CASH FLOW',
    'map_income': 'Income',
    'map_expense': 'Expense',
    'map_net': 'Net',
    'map_quick_access': 'QUICK ACCESS',
    'map_counter_op': 'Counter Op',
    'map_prop_owned_badge': 'OWNED',
    'map_prop_front_badge': 'FRONT / SILENT',
    'map_prop_efficiency': 'Efficiency {pct}%',
    'map_prop_efficiency_front': 'Efficiency 0% (Front)',
    'map_prop_radar_drop': 'Radar -3%/wk',
    'map_prop_net_line': 'Net {amount}/wk',
    'map_prop_rev_zero': 'Revenue: 0 TL',
    'map_prop_rev_line': 'Revenue +{amount}/wk',
    'map_prop_upkeep_line': 'Upkeep -{amount}',
    'map_prop_net_gain': 'Net +{pct}%',
    'map_prop_lv_net_gain': 'Lv.{lv}: Net +{pct}%',
    'map_prop_activate': 'Activate',
    'map_prop_silence': 'Silence',
    'map_prop_upgrade_btn': 'Upgrade Lv.{lv} • {cost}',
    'map_prop_max_lv': 'MAXIMUM (Lv.3)',
    'map_prop_lv_badge': 'Lv.{lv}',

    // Game Modes & Progressive Unlock / VIP Lock
    'mode_standard_title': 'Standard',
    'mode_standard_short': 'STANDARD',
    'mode_standard_desc':
        'Balanced start, standard radar pace, and classic victory goal.',
    'mode_hard_title': 'Dark / Hard',
    'mode_hard_short': 'HARD',
    'mode_hard_desc':
        'Faster radar heat, harsher crises, and an aggressive Kuzgun Family.',
    'mode_endless_title': 'Endless Mode',
    'mode_endless_short': 'ENDLESS',
    'mode_endless_desc':
        'No classic victory cap — pure survival focused on breaking records.',
    'mode_sandbox_title': 'Unlimited Budget / Sandbox',
    'mode_sandbox_short': 'SANDBOX',
    'mode_sandbox_desc':
        '10,000,000 TL starting treasury and low radar to freely experiment.',
    'mode_lock_hard': 'Locked • 1 Win or VIP',
    'mode_lock_endless': 'Locked • 3 Ach., Hard Wk 12 or VIP',
    'mode_lock_sandbox': 'Locked • VIP Only',
    'mode_lock_modal_title': 'MODE LOCKED',
    'mode_lock_hard_detail':
        'Unlock Dark / Hard mode by winning at least 1 game (Current: {wins}/1) or activating the VIP / Supporter Pack.',
    'mode_lock_endless_detail':
        'Unlock Endless Mode by completing 3 achievements ({ach}/3), reaching Week 12 in Dark/Hard (Best: Wk {wk}/12), or becoming VIP.',
    'mode_lock_sandbox_detail':
        'Unlimited Budget / Sandbox mode is exclusive to VIP / Supporter members. Activate VIP to unlock all modes immediately.',
    'mode_lock_vip_btn': 'Open VIP / Supporter Pack',

    // Mobile Bottom Sheets, Chips & Network Modules
    'map_btn_properties': 'Properties ({owned}/{total})',
    'map_btn_municipality': 'Municipality ({pct}%)',
    'map_sheet_properties_title': '{region} • Properties',
    'map_sheet_municipality_title': '{region} • Municipality & Local Gov',
    'map_pin_tap_hint': 'Region selected • Tap Properties or tap the pin again',
    'map_muni_perk_50': '50%+ Zoning & Permits: +15% property income',
    'map_muni_perk_75': '75%+ Audit Shield: +20% income, -25% crisis, -10% tenders',
    'map_muni_how_to': 'Increases via Philanthropy (Works/Scholarships/Foundation) and Politics funding.',
    'net_title': 'SHADOW COUNCIL & NETWORK',
    'net_mod_advisors': 'Advisors',
    'net_mod_politics': 'Politics & Gov',
    'net_mod_foundation': 'Foundation & Charity',
    'net_mod_sabotage': 'Sabotage',
    'net_mod_sabotage_sub': 'Dark Ops',
    'net_mod_counter_op': 'Counter Op',
    'net_mod_security': 'Security & Police',
    'net_mod_contacts': 'Shadow Council • Contacts',
    'net_mod_contacts_sub': 'Manage Official, Underground & Tycoon contacts',
    'net_status_ready': 'Ready',
    'net_status_done': 'Done ✓',
    'net_security_sheet_title': 'SECURITY & POLICE',
    'net_stat_recruited': 'CONTACTS',
    'net_stat_upkeep': 'WEEKLY PAY',
    'net_stat_loyalty': 'AVG LOYALTY',
    'net_stat_intel': 'INTEL',
    'net_filter_all': 'All',
    'net_filter_official': 'Official',
    'net_filter_underground': 'Underground',
    'net_filter_boss': 'Tycoons',
    'news_chip_badge': 'BREAKING',
    'news_sheet_title': 'BREAKING NEWS & INTEL FEED',
    'news_sheet_sub': 'Week {week} • Top developments across the city and markets',
    'onb_chip_detail': 'Details',
    'onb_sheet_dismiss': 'Dismiss Guide',

    // Shadow Phone
    'phone_app_messages': 'Messages',
    'phone_app_contacts': 'Contacts',
    'phone_app_calls': 'Calls',
    'phone_app_market': 'Market',
    'phone_app_analysis': 'Analytics',
    'phone_app_auction': 'Auction',
    'phone_app_politics': 'Politics',
    'phone_app_tenders': 'Tenders',
    'phone_app_sabotage': 'Sabotage',
    'phone_badge_open': 'OPEN',
    'phone_os_week': 'WEEK {week} • SHADOW OS v2.7',
    'phone_encrypted_line': 'End-to-End Encrypted Line • Untraceable',
    'phone_status_dialing': 'DIALING...',
    'phone_status_ringing': 'RINGING...',
    'phone_status_incoming': 'INCOMING ENCRYPTED CALL...',
    'phone_status_connected': 'CALL DURATION • {dur}',
    'phone_status_ended': 'CALL ENDED',
    'phone_hint_dialing': 'Establishing end-to-end encrypted line...',
    'phone_hint_ringing': 'Remote encrypted line is ringing...',
    'phone_btn_mute': 'Mute',
    'phone_btn_speaker': 'Speaker',
    'phone_btn_hangup': 'Hang Up',
    'phone_btn_decline': 'Decline',
    'phone_btn_answer': 'Answer',
    'phone_btn_end_call': 'End Call',
    'phone_btn_back_home': 'Back to Home',
    'phone_offer_used':
        'Weekly offer from this line has already been claimed.',
    'phone_call_ended_default': 'Call ended.',

    // Onboarding Banner (First 3 Weeks)
    'onb_w1_title': 'WEEK 1 GUIDE • FIRST STEP',
    'onb_w1_msg':
        'Buy your first property on the Map for steady income, or inspect a right-hand advisor in Network > Advisors.',
    'onb_w1_btn': 'Advisors',
    'onb_w2_title': 'WEEK 2 GUIDE • BALANCE',
    'onb_w2_msg':
        'Balance property income with Market trades and Network contacts; every major move costs AP.',
    'onb_w2_btn': 'Go to Market',
    'onb_w3_title': 'WEEK 3 GUIDE • RADAR & AUCTION',
    'onb_w3_msg':
        'Hitting 100% Radar sends you to Prison! Shadow Auction opens on Week 4, and Elections are on Week 8.',
    'onb_w3_btn': 'Got It',

    // Market / Exchange Screen
    'mkt_badge_official': 'EXCHANGE TERMINAL',
    'mkt_badge_black': 'BLACK MARKET • UNTRACED',
    'mkt_title_official': 'Shadow Exchange & Commodities',
    'mkt_title_black': 'Underground Black Market Channel',
    'mkt_sub_official':
        'Official Rate: Cheaper, but every purchase is logged (Radar +).',
    'mkt_sub_black':
        '+20% markup with zero Radar; sales yield Dirty Cash.',
    'mkt_official_rate': 'Official Rate',
    'mkt_black_market': 'Black Market',
    'mkt_next_week_tooltip': 'Advance 1 Week (Update Prices)',
    'mkt_bank': 'Bank',
    'mkt_bank_debt': 'Bank (Debt)',
    'mkt_auction_open': 'Auction!',
    'mkt_auction_wait': 'Auction ({weeks}wk)',
    'mkt_tenders': 'Tenders',
    'mkt_charts': 'Charts',
    'mkt_portfolio_summary': 'PORTFOLIO SUMMARY • TOTAL VALUE',
    'mkt_total_pnl': 'TOTAL P&L',
    'mkt_portfolio_empty': 'Portfolio Empty',
    'mkt_cat_Tümü': 'All',
    'mkt_cat_Döviz': 'Forex',
    'mkt_cat_Değerli Maden': 'Precious Metals',
    'mkt_cat_Hisse': 'Stocks',
    'mkt_cat_Fon & Emtia': 'Funds & Comm.',
    'mkt_cat_Kripto & Risk': 'Crypto & Risk',
    'mkt_risky_badge': 'RISKY',
    'mkt_owned_avg': 'Owned: {qty} • Avg: {avg}',
    'mkt_sell_1': 'Sell x1',
    'mkt_sell_all': 'All',
    'mkt_buy_1': 'Buy x1',
    'mkt_buy_5': 'Buy x5',
    'mkt_buy_max': 'Max',
    'mkt_buy_max_qty': 'Max ({qty})',

    // Profile VIP, Prestige, Photo Slots & Achievements
    'profile_vip_active': 'VIP / SUPPORTER ACTIVE',
    'profile_vip_pack': 'VIP / SUPPORTER PACK',
    'profile_vip_active_sub':
        'Instant rewards without waiting • Gold theme border active',
    'profile_vip_pack_sub':
        'Ad-free instant rewards, VIP badge & gold theme frame',
    'prestige_0_title': 'Low Profile',
    'prestige_0_sub': 'Still off the radar of paparazzi and high society.',
    'prestige_1_title': 'Rising Socialite',
    'prestige_1_sub':
        'Your name is being whispered across exclusive lounges.',
    'prestige_2_title': 'Society Favorite',
    'prestige_2_sub':
        'Reserved at the head table of the most elite galas.',
    'prestige_3_title': 'Underworld Aristocrat',
    'prestige_3_sub':
        'Your word is law both in the shadows and high society.',
    'prestige_4_title': 'Owner of the City',
    'prestige_4_sub':
        'Undisputed sovereign of the nightlife and elite circles.',
    'photo_slots_header': 'PROFILE PHOTOS (3 SLOTS)',
    'photo_slots_desc':
        'Uploaded photos go through review. Deleting a photo locks that slot for 24 hours.',
    'photo_slot_title': 'Slot {num}',
    'photo_empty_slot': 'Empty Slot',
    'photo_upload': 'Upload',
    'photo_locked': 'Locked',
    'photo_delete': 'Delete',
    'photo_label': 'Photo',
    'photo_delete_title': 'Delete Photo',
    'photo_delete_confirm': 'Delete & Lock',
    'ach_header': 'MISSIONS & ACHIEVEMENTS',
    'ach_desc':
        'Complete short and mid-term objectives to earn cash and Shadow Network bonuses.',
    'ach_rewards_ready': '{count} READY',
    'ach_claimed': 'Claimed',
    'ach_claimed_upper': 'CLAIMED',
    'ach_claim_btn': 'Claim Reward',
    'ach_completed': 'Completed',
    'ach_reward_line': 'Reward: +{money} • +Net {net}%',
    'ach_first_gold_title': 'First Gold Investment',
    'ach_first_gold_desc': 'Buy your first Gold Bullion from the Market.',
    'ach_first_contact_title': 'First Shadow Contact',
    'ach_first_contact_desc':
        'Recruit your first contact from the Shadow Council.',
    'ach_marmara_100_title': 'Master of Marmara',
    'ach_marmara_100_desc':
        'Acquire all properties in Marmara for 100% control.',
    'ach_first_lv3_title': 'Peak Enterprise (Lv.3)',
    'ach_first_lv3_desc': 'Upgrade any owned property to Level 3.',
    'ach_low_radar_5w_title': 'Invisible Hand',
    'ach_low_radar_5w_desc':
        'Survive 5 weeks while keeping State Radar under 20%.',
    'ach_three_regions_title': 'Anatolian Expansion',
    'ach_three_regions_desc':
        'Own properties across at least 3 different regions.',

    // Settings
    'settings_title': 'SETTINGS, AUDIO & LANGUAGE',
    'settings_subtitle':
        'Audio, ambient, and language preferences are saved automatically.',
    'settings_sfx': 'Sound Effects',
    'settings_sfx_sub': 'Clicks, cash, crisis alarms, tenders, and victory cues',
    'settings_music': 'Music / Ambient',
    'settings_music_sub': 'Dark tension background atmosphere loop',
    'settings_language': 'App Language',
    'settings_language_sub': 'Switch interface language between TR and EN',

    // End Game / Empire Report Card
    'end_victory': 'VICTORY',
    'end_game_over': 'GAME OVER',
    'end_report_card': 'EMPIRE REPORT CARD',
    'end_highest_rank': 'Highest Rank Reached',
    'end_peak_income': 'Peak Weekly Income',
    'end_remaining_balance': 'Remaining Balance',
    'end_properties_upgrades': 'Properties & Upgrades',
    'end_conquered_regions': 'Controlled Regions',
    'end_contacts_crises': 'Recruited Contacts & Crises',
    'end_rival_duration': 'Weeks vs. Kuzgun Family',
    'end_select_next_mode': 'SELECT MODE FOR NEW GAME',
    'end_restart': 'PLAY AGAIN',
    'dark_mode_conqueror': 'DARK MODE CONQUEROR',
    'dark_mode_conqueror_sub':
        'Conquered the empire on Dark / Hard mode against relentless pressure!',

    // Share Card
    'share_create_btn': 'CREATE EMPIRE CARD (SHARE)',
    'share_copy_btn': 'COPY TO CLIPBOARD (SHARE)',
    'share_copied_btn': 'COPIED TO CLIPBOARD!',
    'share_total_wealth': 'TOTAL WEALTH',
    'share_week': 'WEEK',
    'share_regions': 'REGIONS',
    'share_advisors': 'ADVISORS',
    'share_prestige': 'PRESTIGE',
    'share_membership': 'STATUS',
    'close': 'Close',
  };
}
