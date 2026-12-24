import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'web_synth_sound_stub.dart'
    if (dart.library.js_interop) 'web_synth_sound_web.dart';

/// Oyun içi dinamik arka plan müzik katmanları.
enum BgmTrack {
  /// Ana arka plan (Harita, Piyasa, Ağ, Profil — sürekli döngü).
  main,

  /// Ara sahne / strateji modalları (Kurmaylar, Siyaset, Banka, Vakıf, Hikâye vb.).
  ambient,

  /// Kriz Masası, Karşı Operasyonlar, Sabotaj ve Cezaevi gerilimi.
  crisis,

  /// Zafer, büyük anlaşma (Ateşkes), ihale/müzayede kazanımı ve başarı anları.
  triumph,
}

/// Oyun içi ses efektlerini ve 4 katmanlı arka plan müzik sistemini Android
/// (release APK), iOS ve Web (Chrome) uyumlu biçimde yöneten servis.
///
/// Öncelik sırası:
/// 1. `assets/sounds/` altında gerçek `.mp3` / `.wav` / `.m4a` dosyaları varsa
///    `audioplayers` üzerinden doğru `AudioContext` ve fade geçişiyle oynatır.
/// 2. Dosya bulunamazsa:
///    - Web (Chrome) üzerinde Web Audio API ile sentetik ses/ambiyans üretir.
///    - Mobilde dokunsal / sistem geri bildirimi verir.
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

  final AudioPlayer _sfxPlayer = AudioPlayer(playerId: 'golge_sfx_player');
  final AudioPlayer _musicPlayer = AudioPlayer(playerId: 'golge_music_player');
  final WebSynthSound _webSynth = WebSynthSound();

  bool _isSfxEnabled = true;
  bool _isMusicEnabled = true;
  bool _isInitialized = false;
  bool _ambientPendingGesture = false;
  Set<String> _availableAssets = const {};

  BgmTrack _baseTrack = BgmTrack.main;
  BgmTrack _currentTrack = BgmTrack.main;
  String? _playingRelativePath;
  double _currentMusicVolume = 0.0;
  int _musicTransitionToken = 0;
  Timer? _triumphRestoreTimer;

  bool get isSfxEnabled => _isSfxEnabled;
  bool get isMusicEnabled => _isMusicEnabled;
  BgmTrack get currentTrack => _currentTrack;

  /// Kayıtlı ses tercihlerini, Android AudioContext yapılandırmasını ve
  /// mevcut ses varlıklarını yükler.
  Future<void> init() async {
    if (_isInitialized) return;
    _isInitialized = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      _isSfxEnabled = prefs.getBool(_sfxPrefKey) ?? true;
      _isMusicEnabled = prefs.getBool(_musicPrefKey) ?? true;
    } catch (e) {
      debugPrint('[SoundService] Tercihler okunamadı: $e');
      _isSfxEnabled = true;
      _isMusicEnabled = true;
    }

    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _availableAssets = manifest.listAssets().toSet();
    } catch (e) {
      debugPrint('[SoundService] AssetManifest yüklenemedi: $e');
      _availableAssets = const {};
    }

    await _configureAudioPlayers();

    if (_isMusicEnabled) {
      await _startTrack(_currentTrack, fadeIn: true);
    }
  }

  /// Android / iOS cihazlarda müzik ve ses efektlerinin birbirinin ses odağını
  /// (AudioFocus) kesmeden eşzamanlı çalması için AudioContext ayarlar.
  Future<void> _configureAudioPlayers() async {
    try {
      // audioplayers'ın AssetSource sınıfı varsayılan olarak "assets/" önekini
      // kendisi ekler; açıkça sabitlenerek çift önek çakışması engellenir.
      AudioCache.instance.prefix = 'assets/';

      if (!kIsWeb) {
        final musicContext = AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.gain,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.ambient,
            options: const {AVAudioSessionOptions.mixWithOthers},
          ),
        );

        // Efekt oynatıcısında AudioFocus.none kullanılır; aksi halde her tıklama
        // veya kasa sesi Android'de arka plan müziğini duraklatır.
        final sfxContext = AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.ambient,
            options: const {AVAudioSessionOptions.mixWithOthers},
          ),
        );

        await AudioPlayer.global.setAudioContext(musicContext);
        await _musicPlayer.setAudioContext(musicContext);
        await _sfxPlayer.setAudioContext(sfxContext);
      }

      await _musicPlayer.setPlayerMode(PlayerMode.mediaPlayer);
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);

      await _sfxPlayer.setPlayerMode(PlayerMode.mediaPlayer);
      await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
    } catch (e) {
      debugPrint('[SoundService] AudioContext / oynatıcı kurulum hatası: $e');
    }
  }

  /// Ses efektlerini açar/kapatır ve tercihi SharedPreferences'a kaydeder.
  Future<void> setSfxEnabled(bool enabled) async {
    _isSfxEnabled = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_sfxPrefKey, enabled);
    } catch (e) {
      debugPrint('[SoundService] SFX tercihi kaydedilemedi: $e');
    }

    if (enabled) {
      await playClick();
    }
  }

  /// Arka plan müziği / atmosferi açar/kapatır ve tercihi kaydeder.
  /// Kapandığında çalan tüm BGM katmanlarını anında susturur.
  Future<void> setMusicEnabled(bool enabled) async {
    _isMusicEnabled = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_musicPrefKey, enabled);
    } catch (e) {
      debugPrint('[SoundService] Müzik tercihi kaydedilemedi: $e');
    }

    _triumphRestoreTimer?.cancel();
    _triumphRestoreTimer = null;

    if (enabled) {
      await _startTrack(_currentTrack, fadeIn: true, forceRestart: true);
    } else {
      _musicTransitionToken++;
      _ambientPendingGesture = false;
      _playingRelativePath = null;
      _currentMusicVolume = 0.0;
      _webSynth.stopAmbient();
      try {
        await _musicPlayer.stop();
      } catch (e) {
        debugPrint('[SoundService] Müzik durdurulamadı: $e');
      }
    }
  }

  /// Aktif ekran veya pencereye göre arka plan müziğini yumuşak geçişle değiştirir.
  Future<void> setBgmTrack(
    BgmTrack track, {
    bool forceRestart = false,
  }) async {
    _triumphRestoreTimer?.cancel();
    _triumphRestoreTimer = null;
    if (track != BgmTrack.triumph) {
      _baseTrack = track;
    }
    _currentTrack = track;

    if (!_isInitialized || !_isMusicEnabled) return;
    await _startTrack(track, fadeIn: true, forceRestart: forceRestart);
  }

  /// Büyük anlaşma, ihale veya müzayede kazanımı gibi anlarda `bgm_triumph`
  /// parçasını kısa bir zafer bölümü olarak çalar ve ardından önceki BGM'e döner.
  Future<void> playTriumphMoment({
    Duration duration = const Duration(seconds: 12),
  }) async {
    _triumphRestoreTimer?.cancel();
    _triumphRestoreTimer = null;
    _currentTrack = BgmTrack.triumph;

    if (!_isInitialized || !_isMusicEnabled) return;
    await _startTrack(BgmTrack.triumph, fadeIn: true, forceRestart: true);

    _triumphRestoreTimer = Timer(duration, () {
      if (_currentTrack == BgmTrack.triumph && _isMusicEnabled) {
        _currentTrack = _baseTrack;
        unawaited(_startTrack(_baseTrack, fadeIn: true));
      }
    });
  }

  /// Mülk alma, piyasa al-sat veya kişi bağlama (kasa/onay) sesi.
  Future<void> playPurchaseOrCash() => _playSfx(sfxCashName, volume: 0.78);

  /// Mülk yükseltme (Sv.2 / Sv.3) sesi.
  Future<void> playUpgrade() => _playSfx(sfxUpgradeName, volume: 0.85);

  /// Hafta atlama geçiş sesi.
  Future<void> playWeekTransition() => _playSfx(sfxWeekName, volume: 0.72);

  /// Kriz ekranı veya rakip aile hamlesi uyarı sesi.
  Future<void> playAlert() => _playSfx(sfxAlertName, volume: 0.82);

  /// Görev / başarım ödülü alma sesi.
  Future<void> playReward() => _playSfx(sfxRewardName, volume: 0.90);

  /// Menü geçişi / hafif dokunma sesi.
  Future<void> playClick() => _playSfx(sfxClickName, volume: 0.55);

  /// Yeni şifreli mesaj (Gölge Hat) geldiğinde çalınan bildirim sesi.
  Future<void> playMessageReceived() => _playSfx(sfxAlertName, volume: 0.58);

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

  double _targetVolumeForTrack(BgmTrack track) {
    switch (track) {
      case BgmTrack.main:
        return 0.34;
      case BgmTrack.ambient:
        return 0.30;
      case BgmTrack.crisis:
        return 0.38;
      case BgmTrack.triumph:
        return 0.42;
    }
  }

  /// `AssetSource` için fazladan `assets/` öneki olmadan en uygun BGM dosyasını seçer.
  String? _resolveMusicTrackAsset(BgmTrack track) {
    final List<String> candidates;
    switch (track) {
      case BgmTrack.main:
        candidates = const [
          'bgm_main.mp3',
          'bgm_main.wav',
          'bgm_main.m4a',
          'music_ambient.wav',
        ];
        break;
      case BgmTrack.ambient:
        candidates = const [
          'bgm_ambient.mp3',
          'bgm_ambient.wav',
          'bgm_ambient.m4a',
          'Unlit_Streets.mp3',
          'music_ambient.wav',
          'bgm_main.mp3',
        ];
        break;
      case BgmTrack.crisis:
        candidates = const [
          'bgm_crisis.mp3',
          'bgm_crisis.wav',
          'bgm_crisis.m4a',
          'bgm_main.mp3',
          'music_ambient.wav',
        ];
        break;
      case BgmTrack.triumph:
        candidates = const [
          'bgm_triumph.mp3',
          'bgm_triumph.wav',
          'bgm_triumph.m4a',
          'bgm_main.mp3',
          'music_ambient.wav',
        ];
        break;
    }

    if (_availableAssets.isNotEmpty) {
      for (final file in candidates) {
        final manifestKey = 'assets/sounds/$file';
        if (_availableAssets.contains(manifestKey)) {
          return 'sounds/$file';
        }
      }
      return null;
    }

    // AssetManifest herhangi bir sebeple boş dönerse bilinen gömülü parçayı dene.
    switch (track) {
      case BgmTrack.main:
        return 'sounds/bgm_main.mp3';
      case BgmTrack.ambient:
        return 'sounds/Unlit_Streets.mp3';
      case BgmTrack.crisis:
        return 'sounds/bgm_crisis.mp3';
      case BgmTrack.triumph:
        return 'sounds/bgm_triumph.mp3';
    }
  }

  /// `AssetSource` için fazladan `assets/` öneki olmadan göreli SFX yolunu çözer.
  String? _resolveRelativeSoundAsset(String baseName) {
    final cleanName = baseName.replaceFirst(RegExp(r'^assets/'), '');
    for (final ext in const ['mp3', 'wav', 'm4a']) {
      final manifestPath = 'assets/sounds/$cleanName.$ext';
      if (_availableAssets.contains(manifestPath)) {
        return 'sounds/$cleanName.$ext';
      }
    }
    if (_availableAssets.isEmpty) {
      return 'sounds/$cleanName.wav';
    }
    return null;
  }

  Future<void> _startTrack(
    BgmTrack track, {
    bool fadeIn = true,
    bool forceRestart = false,
  }) async {
    if (!_isMusicEnabled) return;

    final relativePath = _resolveMusicTrackAsset(track);
    if (relativePath == null) {
      if (kIsWeb) {
        final started = _webSynth.startAmbient(volume: 0.35);
        _ambientPendingGesture = !started;
      }
      return;
    }

    // Aynı parça zaten aktif çalıyorsa gereksiz yere baştan başlatma.
    if (!forceRestart &&
        _playingRelativePath == relativePath &&
        !_ambientPendingGesture) {
      return;
    }

    final token = ++_musicTransitionToken;
    final targetVolume = _targetVolumeForTrack(track);

    try {
      // Eski parça çalıyorsa kısa yumuşak fade-out yap
      if (_playingRelativePath != null && _currentMusicVolume > 0.03) {
        const outSteps = 4;
        final startVol = _currentMusicVolume;
        for (int i = outSteps - 1; i >= 0; i--) {
          if (token != _musicTransitionToken || !_isMusicEnabled) return;
          final v = startVol * (i / outSteps);
          await _musicPlayer.setVolume(v);
          _currentMusicVolume = v;
          await Future<void>.delayed(const Duration(milliseconds: 35));
        }
      }

      if (token != _musicTransitionToken || !_isMusicEnabled) return;

      _webSynth.stopAmbient();
      await _musicPlayer.stop();
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);

      final initialVol = fadeIn ? 0.03 : targetVolume;
      await _musicPlayer.setVolume(initialVol);
      _currentMusicVolume = initialVol;
      await _musicPlayer.play(AssetSource(relativePath));

      if (token != _musicTransitionToken || !_isMusicEnabled) {
        await _musicPlayer.stop();
        return;
      }

      _playingRelativePath = relativePath;
      _ambientPendingGesture = false;

      if (fadeIn) {
        const inSteps = 5;
        for (int i = 1; i <= inSteps; i++) {
          if (token != _musicTransitionToken || !_isMusicEnabled) return;
          final v = targetVolume * (i / inSteps);
          await _musicPlayer.setVolume(v);
          _currentMusicVolume = v;
          await Future<void>.delayed(const Duration(milliseconds: 45));
        }
      }
    } catch (e) {
      debugPrint(
        '[SoundService] BGM oynatılamadı ($track -> $relativePath): $e',
      );
      _playingRelativePath = null;
      _ambientPendingGesture = true;
      if (kIsWeb) {
        final started = _webSynth.startAmbient(volume: 0.35);
        _ambientPendingGesture = !started;
      }
    }
  }

  Future<void> _playSfx(String baseName, {double volume = 0.75}) async {
    if (_ambientPendingGesture && _isMusicEnabled) {
      unawaited(_startTrack(_currentTrack, fadeIn: true, forceRestart: true));
    }
    if (!_isSfxEnabled) return;

    // 1. Öncelik: assets/sounds/ altındaki gerçek .mp3 / .wav / .m4a dosyası
    final relativePath = _resolveRelativeSoundAsset(baseName);
    if (relativePath != null) {
      try {
        await _sfxPlayer.stop();
        await _sfxPlayer.play(
          AssetSource(relativePath),
          volume: volume.clamp(0.0, 1.0),
        );
        return;
      } catch (e) {
        debugPrint('[SoundService] SFX oynatma hatası ($relativePath): $e');
      }
    }

    // 2. Web (Chrome) fallback: Web Audio API ile sentetik ses efektleri
    if (kIsWeb) {
      _webSynth.playEffect(baseName, volume: volume);
      return;
    }

    // 3. Mobil son çare fallback: hafif dokunsal/sistem geri bildirimi
    try {
      if (baseName == sfxAlertName) {
        await HapticFeedback.mediumImpact();
      } else if (baseName == sfxRewardName || baseName == sfxUpgradeName) {
        await HapticFeedback.lightImpact();
      } else {
        await SystemSound.play(SystemSoundType.click);
      }
    } catch (e) {
      debugPrint('[SoundService] Sistem geri bildirim hatası: $e');
    }
  }

  Future<void> dispose() async {
    _musicTransitionToken++;
    _triumphRestoreTimer?.cancel();
    _triumphRestoreTimer = null;
    _webSynth.dispose();
    try {
      await _sfxPlayer.dispose();
      await _musicPlayer.dispose();
    } catch (e) {
      debugPrint('[SoundService] Oynatıcı temizleme hatası: $e');
    }
  }
}
