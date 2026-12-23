/// Mobil ve masaüstü platformlarda Web Audio API'nin çağrılmaması için
/// kullanılan boş (no-op) platform arayüzü.
class WebSynthSound {
  bool playEffect(String effectName, {double volume = 0.75}) => false;

  bool startAmbient({double volume = 0.35}) => false;

  void stopAmbient() {}

  void dispose() {}
}
