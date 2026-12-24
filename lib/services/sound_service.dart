import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'web_synth_sound_stub.dart'
    if (dart.library.js_interop) 'web_synth_sound_web.dart';

/// Oyun içi ses efektlerini ve arka plan atmosfer müziğini Web (Chrome) ve
/// mobil uyumlu biçimde yöneten servis.
///
/// Öncelik sırası:
/// 1. `assets/sounds/` altında gerçek `.mp3` / `.wav` dosyası varsa onu oynatır.
/// 2. Dosya henüz eklenmemişse:
///    - Web (Chrome) üzerinde Web Audio API ile kısa sentetik ses efektleri çalar.
///    - Mobilde hafif sistem sesi / dokunsal geri bildirim verir.
class SoundService {
  static const String _sfxPrefKey = 'golge_imparatorluk_sfx_enabled_v1';
  static const String _musicPrefKey = 'golge_imparatorluk_music_enabled_v1';

  static const String sfxCashName = 'sfx_cash';
  static const String sfxUpgradeName = 'sfx_upgrade';
  static const String sfxWeekName = 'sfx_week';
  static const String sfxAlertName = 'sfx_alert';
  static const String sfxRewardName = 'sfx_reward';
  static const String sfxClickName = 'sfx_click';
  static const String musicAmbientName = 'music_ambient';

  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _musicPlayer = AudioPlayer();
  final WebSynthSound _webSynth = WebSynthSound();

  bool _isSfxEnabled = true;
  bool _isMusicEnabled = true;
  bool _isInitialized = false;
  bool _ambientPendingGesture = false;
  Set<String> _availableAssets = const {};

  bool get isSfxEnabled => _isSfxEnabled;
  bool get isMusicEnabled => _isMusicEnabled;

  /// Kayıtlı ses tercihlerini ve mevcut ses varlıklarını yükler.
  Future<void> init() async {
    if (_isInitialized) return;
    _isInitialized = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      _isSfxEnabled = prefs.getBool(_sfxPrefKey) ?? true;
      _isMusicEnabled = prefs.getBool(_musicPrefKey) ?? true;
    } catch (_) {
      _isSfxEnabled = true;
      _isMusicEnabled = true;
    }

    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _availableAssets = manifest.listAssets().toSet();
    } catch (_) {
      _availableAssets = const {};
    }

    try {
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
    } catch (_) {
      // Platform ses motoru başlatılamazsa fallback modda devam edilir.
    }

    if (_isMusicEnabled) {
      await _startAmbientIfAvailable();
    }
  }

  /// Ses efektlerini açar/kapatır ve tercihi SharedPreferences'a kaydeder.
  Future<void> setSfxEnabled(bool enabled) async {
    _isSfxEnabled = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_sfxPrefKey, enabled);
    } catch (_) {}

    if (enabled) {
      await playClick();
    }
  }

  /// Arka plan müziği / atmosferi açar/kapatır ve tercihi kaydeder.
  Future<void> setMusicEnabled(bool enabled) async {
    _isMusicEnabled = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_musicPrefKey, enabled);
    } catch (_) {}

    if (enabled) {
      await _startAmbientIfAvailable();
    } else {
      _ambientPendingGesture = false;
      _webSynth.stopAmbient();
      try {
        await _musicPlayer.stop();
      } catch (_) {}
    }
  }

  /// Mülk alma, piyasa al-sat veya kişi bağlama (kasa/onay) sesi.
  Future<void> playPurchaseOrCash() => _playSfx(sfxCashName, volume: 0.75);

  /// Mülk yükseltme (Sv.2 / Sv.3) sesi.
  Future<void> playUpgrade() => _playSfx(sfxUpgradeName, volume: 0.85);

  /// Hafta atlama geçiş sesi.
  Future<void> playWeekTransition() => _playSfx(sfxWeekName, volume: 0.70);

  /// Kriz ekranı veya rakip aile hamlesi uyarı sesi.
  Future<void> playAlert() => _playSfx(sfxAlertName, volume: 0.80);

  /// Görev / başarım ödülü alma sesi.
  Future<void> playReward() => _playSfx(sfxRewardName, volume: 0.90);

  /// Menü geçişi / hafif dokunma sesi.
  Future<void> playClick() => _playSfx(sfxClickName, volume: 0.50);

  /// Yeni şifreli mesaj (Gölge Hat) geldiğinde çalınan bildirim sesi.
  Future<void> playMessageReceived() => _playSfx(sfxAlertName, volume: 0.55);

  /// Gölge Hat hızlı yanıt onay sesi.
  Future<void> playQuickReply() => _playSfx(sfxClickName, volume: 0.65);

  /// Kriz dosyası kapatıldığında çalınan sonuç sesi.
  Future<void> playCrisisClosed({required bool isCleanClosure}) =>
      isCleanClosure ? playReward() : playAlert();

  /// Arka plan atmosfer/müzik durumunu tersine çevirir.
  Future<bool> toggleMusic() async {
    await setMusicEnabled(!_isMusicEnabled);
    return _isMusicEnabled;
  }

  /// Ses efektleri durumunu tersine çevirir.
  Future<bool> toggleSfx() async {
    await setSfxEnabled(!_isSfxEnabled);
    return _isSfxEnabled;
  }

  /// İstenen ses dosyasının (.mp3 veya .wav) paket içinde olup olmadığını kontrol eder.
  String? _resolveRelativeSoundAsset(String baseName) {
    final mp3Path = 'assets/sounds/$baseName.mp3';
    if (_availableAssets.contains(mp3Path)) {
      return 'sounds/$baseName.mp3';
    }
    final wavPath = 'assets/sounds/$baseName.wav';
    if (_availableAssets.contains(wavPath)) {
      return 'sounds/$baseName.wav';
    }
    return null;
  }

  Future<void> _startAmbientIfAvailable() async {
    if (!_isMusicEnabled) return;

    // 1. Öncelik: Gerçek müzik dosyası (music_ambient.mp3 / .wav)
    final relativePath = _resolveRelativeSoundAsset(musicAmbientName);
    if (relativePath != null) {
      try {
        await _musicPlayer.setVolume(0.35);
        await _musicPlayer.play(AssetSource(relativePath));
        _ambientPendingGesture = false;
        return;
      } catch (_) {
        // Chrome otomatik oynatma politikası nedeniyle ilk etkileşim beklenebilir.
        _ambientPendingGesture = true;
        return;
      }
    }

    // 2. Fallback: Web üzerinde hafif sentetik karanlık atmosfer
    if (kIsWeb) {
      final started = _webSynth.startAmbient(volume: 0.35);
      _ambientPendingGesture = !started;
    }
  }

  Future<void> _playSfx(String baseName, {double volume = 0.75}) async {
    if (_ambientPendingGesture && _isMusicEnabled) {
      await _startAmbientIfAvailable();
    }
    if (!_isSfxEnabled) return;

    // 1. Öncelik: assets/sounds/ altındaki gerçek .mp3 / .wav dosyası
    final relativePath = _resolveRelativeSoundAsset(baseName);
    if (relativePath != null) {
      try {
        await _sfxPlayer.stop();
        await _sfxPlayer.play(AssetSource(relativePath), volume: volume);
        return;
      } catch (_) {
        // Dosya oynatılamazsa sentetik/sistem fallback'e düşer.
      }
    }

    // 2. Web (Chrome) fallback: Web Audio API ile sentetik ses efektleri
    if (kIsWeb) {
      _webSynth.playEffect(baseName, volume: volume);
      return;
    }

    // 3. Mobil fallback: hafif dokunsal/sistem geri bildirimi
    try {
      if (baseName == sfxAlertName) {
        await HapticFeedback.mediumImpact();
      } else if (baseName == sfxRewardName || baseName == sfxUpgradeName) {
        await HapticFeedback.lightImpact();
      } else {
        await SystemSound.play(SystemSoundType.click);
      }
    } catch (_) {}
  }

  Future<void> dispose() async {
    _webSynth.dispose();
    try {
      await _sfxPlayer.dispose();
      await _musicPlayer.dispose();
    } catch (_) {}
  }
}
