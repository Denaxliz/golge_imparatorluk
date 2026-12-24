import 'sound_service.dart';

/// Tüm oyun içi ses efektlerini (tıklama, para kazanma, kriz/alarm, ihale,
/// cezaevi/kilit, zafer) ve arka plan ambiyansını tek merkezden, güvenli
/// `try/catch` korumasıyla yöneten servis.
///
/// Web (Chrome) otomatik oynatma kısıtları veya eksik ses dosyası durumunda
/// asla hata fırlatmaz; sessizce veya Web Audio sentetik fallback ile sürer.
class AudioService {
  final SoundService _engine = SoundService();

  bool get isSfxEnabled => _engine.isSfxEnabled;
  bool get isMusicEnabled => _engine.isMusicEnabled;

  Future<void> init() async {
    try {
      await _engine.init();
    } catch (_) {
      // Ses motoru başlatılamazsa sessiz modda devam edilir.
    }
  }

  Future<void> setSfxEnabled(bool enabled) async {
    try {
      await _engine.setSfxEnabled(enabled);
    } catch (_) {}
  }

  Future<void> setMusicEnabled(bool enabled) async {
    try {
      await _engine.setMusicEnabled(enabled);
    } catch (_) {}
  }

  Future<bool> toggleSfx() async {
    try {
      return await _engine.toggleSfx();
    } catch (_) {
      return isSfxEnabled;
    }
  }

  Future<bool> toggleMusic() async {
    try {
      return await _engine.toggleMusic();
    } catch (_) {
      return isMusicEnabled;
    }
  }

  /// Menü / buton tıklama sesi.
  Future<void> playClick() async {
    try {
      await _engine.playClick();
    } catch (_) {}
  }

  /// Para kazanma, alım-satım ve nakit akışı sesi.
  Future<void> playCashGain() async {
    try {
      await _engine.playPurchaseOrCash();
    } catch (_) {}
  }

  /// Mülk alımı / nakit harcama uyumluluk metodu.
  Future<void> playPurchaseOrCash() => playCashGain();

  /// Mülk veya kurmay terfi/yükseltme sesi.
  Future<void> playUpgrade() async {
    try {
      await _engine.playUpgrade();
    } catch (_) {}
  }

  /// Hafta atlama geçiş sesi.
  Future<void> playWeekTransition() async {
    try {
      await _engine.playWeekTransition();
    } catch (_) {}
  }

  /// Kriz çıkması, yüksek radar veya rakip hamlesi alarm sesi.
  Future<void> playCrisisAlarm() async {
    try {
      await _engine.playAlert();
    } catch (_) {}
  }

  /// Genel uyarı sesi uyumluluk metodu.
  Future<void> playAlert() => playCrisisAlarm();

  /// Kamu ihalesi veya Gölge Müzayede kazanma sesi.
  Future<void> playTenderWin() async {
    try {
      await _engine.playReward();
    } catch (_) {}
  }

  /// Cezaevine düşme / kilitlenme sesi.
  Future<void> playPrisonLock() async {
    try {
      await _engine.playAlert();
    } catch (_) {}
  }

  /// Oyun zaferi / büyük başarı sesi.
  Future<void> playVictory() async {
    try {
      await _engine.playReward();
    } catch (_) {}
  }

  /// Ödül / görev tamamlama sesi.
  Future<void> playReward() async {
    try {
      await _engine.playReward();
    } catch (_) {}
  }

  /// Yeni şifreli mesaj bildirim sesi.
  Future<void> playMessageReceived() async {
    try {
      await _engine.playMessageReceived();
    } catch (_) {}
  }

  /// Hızlı yanıt gönderme sesi.
  Future<void> playQuickReply() async {
    try {
      await _engine.playQuickReply();
    } catch (_) {}
  }

  /// Kriz kapatma sonuç sesi.
  Future<void> playCrisisClosed({required bool isCleanClosure}) async {
    try {
      await _engine.playCrisisClosed(isCleanClosure: isCleanClosure);
    } catch (_) {}
  }

  Future<void> dispose() async {
    try {
      await _engine.dispose();
    } catch (_) {}
  }
}
