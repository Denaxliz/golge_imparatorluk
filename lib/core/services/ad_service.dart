import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ad_service_stub.dart'
    if (dart.library.io) 'ad_service_mobile.dart';

/// Google AdMob Ödüllü Reklam (Rewarded Ad) ve günlük hak takip servisi.
///
/// Singleton olarak çalışır. Web ortamında (`kIsWeb`) SDK hiç import edilmez
/// ve ödüllü reklam akışı çökmeden doğrudan simüle edilir.
class AdService {
  AdService._();

  static final AdService instance = AdService._();

  /// Google resmi test Ödüllü Reklam Birimi Kimliği (Android).
  /// Google Play yayını öncesi `ad_service_mobile.dart` ve burada gerçek ID ile değiştirin.
  static const String rewardedAdUnitId =
      'ca-app-pub-3940256099942544/5224354917';

  /// Günlük maksimum ödüllü reklam izleme limiti.
  static const int maxDailyRewards = 3;

  static const String _prefDateKey = 'ad_reward_date';
  static const String _prefCountKey = 'ad_reward_count';

  final PlatformAdClient _client = PlatformAdClient();
  bool _isInitialized = false;

  /// Şu anda gösterime hazır bir ödüllü reklam olup olmadığını döndürür.
  /// Web ortamında simülasyon desteklendiği için her zaman `true` döner.
  bool get isRewardedAdReady => kIsWeb || _client.isAdReady;

  /// Reklam SDK'sını başlatır ve ilk ödüllü reklamı önceden yükler.
  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;

    if (kIsWeb) return;

    try {
      await _client.initialize();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AdService.initialize error: $e');
      }
    }
  }

  /// Yeni bir ödüllü reklamı arka planda yükler.
  void loadRewardedAd() {
    if (kIsWeb) return;
    try {
      _client.loadRewardedAd();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AdService.loadRewardedAd error: $e');
      }
    }
  }

  String _todayKey() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  /// Bugün için kalan ödüllü reklam izleme hakkını döndürür (0..3).
  Future<int> getRemainingDailyRewards() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = _todayKey();
      final savedDate = prefs.getString(_prefDateKey);

      if (savedDate != today) {
        return maxDailyRewards;
      }

      final used = prefs.getInt(_prefCountKey) ?? 0;
      final remaining = maxDailyRewards - used;
      if (remaining < 0) return 0;
      if (remaining > maxDailyRewards) return maxDailyRewards;
      return remaining;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AdService.getRemainingDailyRewards error: $e');
      }
      return maxDailyRewards;
    }
  }

  Future<void> _incrementDailyRewardCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = _todayKey();
      final savedDate = prefs.getString(_prefDateKey);
      final used = savedDate == today ? (prefs.getInt(_prefCountKey) ?? 0) : 0;

      await prefs.setString(_prefDateKey, today);
      await prefs.setInt(_prefCountKey, used + 1);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AdService._incrementDailyRewardCount error: $e');
      }
    }
  }

  /// Ödüllü reklamı gösterir.
  ///
  /// Günlük hak dolduysa veya reklam hazır değilse [onError] çağrılır.
  /// Kullanıcı reklamı tamamlayıp ödülü kazandığında [onUserEarnedReward] çağrılır.
  Future<void> showRewardedAd({
    required VoidCallback onUserEarnedReward,
    required ValueChanged<String> onError,
  }) async {
    try {
      final remaining = await getRemainingDailyRewards();
      if (remaining <= 0) {
        onError(
          'Günlük acil destek limitiniz doldu ($maxDailyRewards/$maxDailyRewards). Yarın tekrar deneyin.',
        );
        return;
      }

      // Web ortamında reklam akışını doğrudan simüle et.
      if (kIsWeb) {
        await _incrementDailyRewardCount();
        onUserEarnedReward();
        return;
      }

      await _client.showRewardedAd(
        onEarned: () async {
          await _incrementDailyRewardCount();
          onUserEarnedReward();
        },
        onError: onError,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AdService.showRewardedAd error: $e');
      }
      onError('Reklam başlatılırken bir hata oluştu.');
    }
  }
}
