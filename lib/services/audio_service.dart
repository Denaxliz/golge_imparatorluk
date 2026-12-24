import 'package:flutter/foundation.dart';
import '../widgets/tactile_card.dart';
import 'sound_service.dart';

export 'sound_service.dart' show BgmTrack;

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
    } catch (e) {
      debugPrint('[AudioService] init hatası: $e');
    }
  }

  Future<void> setSfxEnabled(bool enabled) async {
    try {
      await _engine.setSfxEnabled(enabled);
    } catch (e) {
      debugPrint('[AudioService] setSfxEnabled hatası: $e');
    }
  }

  Future<void> setMusicEnabled(bool enabled) async {
    try {
      await _engine.setMusicEnabled(enabled);
    } catch (e) {
      debugPrint('[AudioService] setMusicEnabled hatası: $e');
    }
  }

  Future<bool> toggleSfx() async {
    try {
      return await _engine.toggleSfx();
    } catch (e) {
      debugPrint('[AudioService] toggleSfx hatası: $e');
      return isSfxEnabled;
    }
  }

  Future<bool> toggleMusic() async {
    try {
      return await _engine.toggleMusic();
    } catch (e) {
      debugPrint('[AudioService] toggleMusic hatası: $e');
      return isMusicEnabled;
    }
  }

  /// Aktif ekran/pencereye göre arka plan müziğini yumuşak geçişle değiştirir.
  Future<void> setBgmTrack(
    BgmTrack track, {
    bool forceRestart = false,
  }) async {
    try {
      await _engine.setBgmTrack(track, forceRestart: forceRestart);
    } catch (e) {
      debugPrint('[AudioService] setBgmTrack hatası ($track): $e');
    }
  }

  /// Anlaşma, ihale veya büyük başarı anlarında zafer müziği geçişi çalar.
  Future<void> playTriumphMoment({
    Duration duration = const Duration(seconds: 12),
  }) async {
    try {
      await _engine.playTriumphMoment(duration: duration);
    } catch (e) {
      debugPrint('[AudioService] playTriumphMoment hatası: $e');
    }
  }

  void _hapticLight() => AppHaptics.light();

  void _hapticMedium() => AppHaptics.medium();

  /// Menü / buton tıklama sesi.
  Future<void> playClick() async {
    _hapticLight();
    try {
      await _engine.playClick();
    } catch (e) {
      debugPrint('[AudioService] playClick hatası: $e');
    }
  }

  /// Para kazanma, alım-satım ve nakit akışı sesi.
  Future<void> playCashGain() async {
    _hapticLight();
    try {
      await _engine.playPurchaseOrCash();
    } catch (e) {
      debugPrint('[AudioService] playCashGain hatası: $e');
    }
  }

  /// Mülk alımı / nakit harcama uyumluluk metodu.
  Future<void> playPurchaseOrCash() => playCashGain();

  /// Mülk veya kurmay terfi/yükseltme sesi.
  Future<void> playUpgrade() async {
    _hapticLight();
    try {
      await _engine.playUpgrade();
    } catch (e) {
      debugPrint('[AudioService] playUpgrade hatası: $e');
    }
  }

  /// Hafta atlama geçiş sesi.
  Future<void> playWeekTransition() async {
    _hapticMedium();
    try {
      await _engine.playWeekTransition();
    } catch (e) {
      debugPrint('[AudioService] playWeekTransition hatası: $e');
    }
  }

  /// Kriz çıkması, yüksek radar veya rakip hamlesi alarm sesi.
  Future<void> playCrisisAlarm() async {
    _hapticMedium();
    try {
      await _engine.playAlert();
    } catch (e) {
      debugPrint('[AudioService] playCrisisAlarm hatası: $e');
    }
  }

  /// Genel uyarı sesi uyumluluk metodu.
  Future<void> playAlert() => playCrisisAlarm();

  /// Kamu ihalesi veya Gölge Müzayede kazanma sesi.
  Future<void> playTenderWin() async {
    _hapticMedium();
    try {
      await _engine.playReward();
      await _engine.playTriumphMoment();
    } catch (e) {
      debugPrint('[AudioService] playTenderWin hatası: $e');
    }
  }

  /// Cezaevine düşme / kilitlenme sesi.
  Future<void> playPrisonLock() async {
    _hapticMedium();
    try {
      await _engine.playAlert();
      await _engine.setBgmTrack(BgmTrack.crisis);
    } catch (e) {
      debugPrint('[AudioService] playPrisonLock hatası: $e');
    }
  }

  /// Oyun zaferi / büyük başarı sesi.
  Future<void> playVictory() async {
    _hapticMedium();
    try {
      await _engine.playReward();
      await _engine.setBgmTrack(BgmTrack.triumph, forceRestart: true);
    } catch (e) {
      debugPrint('[AudioService] playVictory hatası: $e');
    }
  }

  /// Ödül / görev tamamlama sesi.
  Future<void> playReward() async {
    _hapticLight();
    try {
      await _engine.playReward();
    } catch (e) {
      debugPrint('[AudioService] playReward hatası: $e');
    }
  }

  /// Yeni şifreli mesaj bildirim sesi.
  Future<void> playMessageReceived() async {
    try {
      await _engine.playMessageReceived();
    } catch (e) {
      debugPrint('[AudioService] playMessageReceived hatası: $e');
    }
  }

  /// Hızlı yanıt gönderme sesi.
  Future<void> playQuickReply() async {
    try {
      await _engine.playQuickReply();
    } catch (e) {
      debugPrint('[AudioService] playQuickReply hatası: $e');
    }
  }

  /// Kriz kapatma sonuç sesi.
  Future<void> playCrisisClosed({required bool isCleanClosure}) async {
    try {
      await _engine.playCrisisClosed(isCleanClosure: isCleanClosure);
    } catch (e) {
      debugPrint('[AudioService] playCrisisClosed hatası: $e');
    }
  }

  Future<void> dispose() async {
    try {
      await _engine.dispose();
    } catch (e) {
      debugPrint('[AudioService] dispose hatası: $e');
    }
  }
}
