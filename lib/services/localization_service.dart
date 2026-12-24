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

    // Alt Gezinme Menüsü
    'nav_map': 'Harita',
    'nav_market': 'Piyasa',
    'nav_network': 'Ağ',
    'nav_crisis': 'Kriz',
    'nav_profile': 'Profil',

    // Üst Durum Paneli (HUD)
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

    // Bottom Navigation
    'nav_map': 'Map',
    'nav_market': 'Market',
    'nav_network': 'Network',
    'nav_crisis': 'Crisis',
    'nav_profile': 'Profile',

    // Top Status Panel (HUD)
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
