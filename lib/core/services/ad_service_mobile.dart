import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Android / iOS platformları için gerçek Google AdMob uygulaması.
class PlatformAdClient {
  /// Google resmi test Ödüllü Reklam Birimi Kimliği (Android).
  /// Google Play yayını öncesi gerçek AdMob Rewarded Ad Unit ID ile değiştirin.
  static const String rewardedAdUnitId =
      'ca-app-pub-3940256099942544/5224354917';

  RewardedAd? _rewardedAd;
  bool _isLoadingAd = false;
  bool _isShowingAd = false;

  bool get isAdReady => _rewardedAd != null;

  Future<void> initialize() async {
    try {
      await MobileAds.instance.initialize();
      loadRewardedAd();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AdService mobile init error: $e');
      }
    }
  }

  void loadRewardedAd() {
    if (_isLoadingAd || _rewardedAd != null) return;
    _isLoadingAd = true;

    try {
      RewardedAd.load(
        adUnitId: rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (RewardedAd ad) {
            _rewardedAd = ad;
            _isLoadingAd = false;
          },
          onAdFailedToLoad: (LoadAdError error) {
            _rewardedAd = null;
            _isLoadingAd = false;
            if (kDebugMode) {
              debugPrint('AdService.loadRewardedAd failed: ${error.message}');
            }
          },
        ),
      );
    } catch (e) {
      _rewardedAd = null;
      _isLoadingAd = false;
      if (kDebugMode) {
        debugPrint('AdService.loadRewardedAd error: $e');
      }
    }
  }

  Future<void> showRewardedAd({
    required Future<void> Function() onEarned,
    required ValueChanged<String> onError,
  }) async {
    if (_isShowingAd) return;

    final ad = _rewardedAd;
    if (ad == null) {
      loadRewardedAd();
      onError(
        'Reklam şu anda hazır değil. Lütfen birkaç saniye sonra tekrar deneyin.',
      );
      return;
    }

    _isShowingAd = true;
    _rewardedAd = null;
    bool earned = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (RewardedAd dismissedAd) {
        dismissedAd.dispose();
        _isShowingAd = false;
        loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent:
          (RewardedAd failedAd, AdError error) {
        failedAd.dispose();
        _isShowingAd = false;
        loadRewardedAd();
        if (!earned) {
          onError('Reklam gösterilemedi. Lütfen tekrar deneyin.');
        }
      },
    );

    try {
      await ad.show(
        onUserEarnedReward: (AdWithoutView adView, RewardItem reward) async {
          earned = true;
          await onEarned();
        },
      );
    } catch (e) {
      ad.dispose();
      _isShowingAd = false;
      loadRewardedAd();
      onError('Reklam başlatılırken bir hata oluştu.');
    }
  }
}
