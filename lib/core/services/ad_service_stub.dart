import 'package:flutter/foundation.dart';

/// Web ve mobil dışı platformlar için güvenli yer tutucu (stub) uygulama.
/// `google_mobile_ads` paketi bu dosyada hiç import edilmez.
class PlatformAdClient {
  bool get isAdReady => true;

  Future<void> initialize() async {}

  void loadRewardedAd() {}

  Future<void> showRewardedAd({
    required Future<void> Function() onEarned,
    required ValueChanged<String> onError,
  }) async {
    await onEarned();
  }
}
