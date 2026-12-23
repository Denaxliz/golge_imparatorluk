import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Web (Chrome) üzerinde `assets/sounds/` dosyaları henüz eklenmemişken
/// Web Audio API ile kısa ve şık sentetik ses efektleri üreten yardımcı sınıf.
class WebSynthSound {
  JSObject? _audioContext;
  JSObject? _ambientOscLow;
  JSObject? _ambientOscFifth;
  JSObject? _ambientGain;
  bool _isAmbientRunning = false;

  JSObject? _ensureContext() {
    try {
      if (_audioContext == null) {
        final ctor =
            globalContext['AudioContext'] ?? globalContext['webkitAudioContext'];
        if (ctor == null || !ctor.isA<JSFunction>()) return null;
        _audioContext = (ctor as JSFunction).callAsConstructor<JSObject>();
      }

      final ctx = _audioContext;
      if (ctx == null) return null;

      final state = ctx.getProperty<JSString?>('state'.toJS)?.toDart;
      if (state == 'suspended') {
        ctx.callMethod<JSAny?>('resume'.toJS);
      }
      return ctx;
    } catch (_) {
      return null;
    }
  }

  /// İstenen oyun olayına uygun sentetik Web Audio efekti çalar.
  bool playEffect(String effectName, {double volume = 0.75}) {
    final ctx = _ensureContext();
    if (ctx == null) return false;

    try {
      final now = ctx.getProperty<JSNumber>('currentTime'.toJS).toDartDouble;
      final gainScale = volume.clamp(0.1, 1.0);

      switch (effectName) {
        case 'sfx_click':
          // Kısa ve temiz dokunma klik sesi
          _scheduleTone(
            ctx: ctx,
            waveType: 'triangle',
            startFreq: 960,
            endFreq: 520,
            startTime: now,
            durationSec: 0.045,
            peakGain: 0.11 * gainScale,
          );
          return true;

        case 'sfx_cash':
          // Mülk alma / piyasa al-sat: iki notalı onay & kasa tonu
          _scheduleTone(
            ctx: ctx,
            waveType: 'triangle',
            startFreq: 880,
            endFreq: 900,
            startTime: now,
            durationSec: 0.075,
            peakGain: 0.12 * gainScale,
          );
          _scheduleTone(
            ctx: ctx,
            waveType: 'sine',
            startFreq: 1318.5,
            endFreq: 1340,
            startTime: now + 0.065,
            durationSec: 0.15,
            peakGain: 0.14 * gainScale,
          );
          return true;

        case 'sfx_upgrade':
          // Mülk yükseltme: yükselen 3 notalı parlak arpej
          _scheduleTone(
            ctx: ctx,
            waveType: 'triangle',
            startFreq: 523.25,
            endFreq: 540,
            startTime: now,
            durationSec: 0.09,
            peakGain: 0.12 * gainScale,
          );
          _scheduleTone(
            ctx: ctx,
            waveType: 'triangle',
            startFreq: 659.25,
            endFreq: 675,
            startTime: now + 0.075,
            durationSec: 0.10,
            peakGain: 0.13 * gainScale,
          );
          _scheduleTone(
            ctx: ctx,
            waveType: 'sine',
            startFreq: 1046.5,
            endFreq: 1080,
            startTime: now + 0.15,
            durationSec: 0.18,
            peakGain: 0.15 * gainScale,
          );
          return true;

        case 'sfx_week':
          // Hafta atlama: yumuşak iki aşamalı geçiş tonu
          _scheduleTone(
            ctx: ctx,
            waveType: 'sine',
            startFreq: 330,
            endFreq: 440,
            startTime: now,
            durationSec: 0.18,
            peakGain: 0.10 * gainScale,
          );
          _scheduleTone(
            ctx: ctx,
            waveType: 'sine',
            startFreq: 440,
            endFreq: 554.37,
            startTime: now + 0.11,
            durationSec: 0.16,
            peakGain: 0.08 * gainScale,
          );
          return true;

        case 'sfx_alert':
          // Kriz / rakip hamlesi: iki kısa gerilimli uyarı bipi
          _scheduleTone(
            ctx: ctx,
            waveType: 'sawtooth',
            startFreq: 460,
            endFreq: 420,
            startTime: now,
            durationSec: 0.09,
            peakGain: 0.08 * gainScale,
          );
          _scheduleTone(
            ctx: ctx,
            waveType: 'sawtooth',
            startFreq: 370,
            endFreq: 320,
            startTime: now + 0.11,
            durationSec: 0.13,
            peakGain: 0.09 * gainScale,
          );
          return true;

        case 'sfx_reward':
          // Görev ödülü: 4 notalı parlak zafer akoru
          const notes = [523.25, 659.25, 783.99, 1046.5];
          for (int i = 0; i < notes.length; i++) {
            _scheduleTone(
              ctx: ctx,
              waveType: i == notes.length - 1 ? 'sine' : 'triangle',
              startFreq: notes[i],
              endFreq: notes[i] * 1.01,
              startTime: now + (i * 0.065),
              durationSec: i == notes.length - 1 ? 0.24 : 0.09,
              peakGain: 0.13 * gainScale,
            );
          }
          return true;

        default:
          _scheduleTone(
            ctx: ctx,
            waveType: 'sine',
            startFreq: 720,
            endFreq: 600,
            startTime: now,
            durationSec: 0.06,
            peakGain: 0.09 * gainScale,
          );
          return true;
      }
    } catch (_) {
      return false;
    }
  }

  /// Gerçek müzik dosyası yoksa çok hafif karanlık sinüs atmosfer sesi başlatır.
  bool startAmbient({double volume = 0.35}) {
    if (_isAmbientRunning) return true;
    final ctx = _ensureContext();
    if (ctx == null) return false;

    try {
      final state = ctx.getProperty<JSString?>('state'.toJS)?.toDart;
      if (state == 'suspended') {
        // Tarayıcı kullanıcı etkileşimi bekliyorsa ilk tıklamada tekrar denenir.
        return false;
      }

      final now = ctx.getProperty<JSNumber>('currentTime'.toJS).toDartDouble;
      final destination = ctx.getProperty<JSObject>('destination'.toJS);

      final gain = ctx.callMethod<JSObject>('createGain'.toJS);
      final gainParam = gain.getProperty<JSObject>('gain'.toJS);
      final targetGain = (0.045 * volume).clamp(0.008, 0.03);
      gainParam.callMethod<JSAny?>('setValueAtTime'.toJS, 0.0001.toJS, now.toJS);
      gainParam.callMethod<JSAny?>(
        'linearRampToValueAtTime'.toJS,
        targetGain.toJS,
        (now + 0.8).toJS,
      );
      gain.callMethod<JSAny?>('connect'.toJS, destination);

      final oscLow = ctx.callMethod<JSObject>('createOscillator'.toJS);
      oscLow.setProperty('type'.toJS, 'sine'.toJS);
      oscLow
          .getProperty<JSObject>('frequency'.toJS)
          .callMethod<JSAny?>('setValueAtTime'.toJS, 55.0.toJS, now.toJS);
      oscLow.callMethod<JSAny?>('connect'.toJS, gain);
      oscLow.callMethod<JSAny?>('start'.toJS, now.toJS);

      final oscFifth = ctx.callMethod<JSObject>('createOscillator'.toJS);
      oscFifth.setProperty('type'.toJS, 'sine'.toJS);
      oscFifth
          .getProperty<JSObject>('frequency'.toJS)
          .callMethod<JSAny?>('setValueAtTime'.toJS, 82.41.toJS, now.toJS);
      oscFifth.callMethod<JSAny?>('connect'.toJS, gain);
      oscFifth.callMethod<JSAny?>('start'.toJS, now.toJS);

      _ambientOscLow = oscLow;
      _ambientOscFifth = oscFifth;
      _ambientGain = gain;
      _isAmbientRunning = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Sentetik arka plan atmosferini yumuşakça durdurur.
  void stopAmbient() {
    if (!_isAmbientRunning) return;
    try {
      final ctx = _audioContext;
      final now = ctx != null
          ? ctx.getProperty<JSNumber>('currentTime'.toJS).toDartDouble
          : 0.0;
      final gainParam = _ambientGain?.getProperty<JSObject>('gain'.toJS);
      gainParam?.callMethod<JSAny?>(
        'linearRampToValueAtTime'.toJS,
        0.0001.toJS,
        (now + 0.25).toJS,
      );
      _ambientOscLow?.callMethod<JSAny?>('stop'.toJS, (now + 0.28).toJS);
      _ambientOscFifth?.callMethod<JSAny?>('stop'.toJS, (now + 0.28).toJS);
    } catch (_) {}

    _ambientOscLow = null;
    _ambientOscFifth = null;
    _ambientGain = null;
    _isAmbientRunning = false;
  }

  void dispose() {
    stopAmbient();
    try {
      _audioContext?.callMethod<JSAny?>('close'.toJS);
    } catch (_) {}
    _audioContext = null;
  }

  void _scheduleTone({
    required JSObject ctx,
    required String waveType,
    required double startFreq,
    required double endFreq,
    required double startTime,
    required double durationSec,
    required double peakGain,
  }) {
    final osc = ctx.callMethod<JSObject>('createOscillator'.toJS);
    final gain = ctx.callMethod<JSObject>('createGain'.toJS);
    final destination = ctx.getProperty<JSObject>('destination'.toJS);

    osc.setProperty('type'.toJS, waveType.toJS);

    final freqParam = osc.getProperty<JSObject>('frequency'.toJS);
    freqParam.callMethod<JSAny?>(
      'setValueAtTime'.toJS,
      startFreq.toJS,
      startTime.toJS,
    );
    freqParam.callMethod<JSAny?>(
      'exponentialRampToValueAtTime'.toJS,
      endFreq.clamp(20.0, 20000.0).toJS,
      (startTime + durationSec).toJS,
    );

    final attack = (durationSec * 0.14).clamp(0.005, 0.025);
    final gainParam = gain.getProperty<JSObject>('gain'.toJS);
    gainParam.callMethod<JSAny?>(
      'setValueAtTime'.toJS,
      0.0001.toJS,
      startTime.toJS,
    );
    gainParam.callMethod<JSAny?>(
      'linearRampToValueAtTime'.toJS,
      peakGain.clamp(0.001, 0.35).toJS,
      (startTime + attack).toJS,
    );
    gainParam.callMethod<JSAny?>(
      'exponentialRampToValueAtTime'.toJS,
      0.0001.toJS,
      (startTime + durationSec).toJS,
    );

    osc.callMethod<JSAny?>('connect'.toJS, gain);
    gain.callMethod<JSAny?>('connect'.toJS, destination);

    osc.callMethod<JSAny?>('start'.toJS, startTime.toJS);
    osc.callMethod<JSAny?>('stop'.toJS, (startTime + durationSec + 0.02).toJS);
  }
}
