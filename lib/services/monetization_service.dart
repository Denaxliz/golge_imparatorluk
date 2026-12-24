import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ödüllü reklam (Rewarded Ad) ve tek seferlik VIP / Destekçi Paketi altyapısı.
///
/// İleride mobil için Google AdMob (`google_mobile_ads`) veya Web için
/// AdSense / H5 Games Ads SDK entegrasyonu yalnızca `showRewardedAd` içindeki
/// reklam oynatma adımını değiştirerek doğrudan bağlanabilir.
class MonetizationService {
  static const String _vipKey = 'golge_imparatorluk_is_vip_v1';
  static const String _dailyCountKey = 'golge_imparatorluk_daily_ad_count_v1';
  static const String _dailyDateKey = 'golge_imparatorluk_daily_ad_date_v1';
  static const String _shadowCoinsKey = 'golge_imparatorluk_shadow_coins_v1';

  bool _isVip = false;
  int _dailyAdRewardCount = 0;
  int _shadowCoins = 0;

  bool get isVip => _isVip;
  int get dailyAdRewardCount => _dailyAdRewardCount;
  int get shadowCoins => _shadowCoins;

  String _todayKey() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  /// Kayıtlı VIP durumunu, günlük reklam sayacını ve hesap geneli Gölge Coin bakiyesini yükler.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isVip = prefs.getBool(_vipKey) ?? false;
    _shadowCoins = (prefs.getInt(_shadowCoinsKey) ?? 0).clamp(0, 999999999);

    final savedDate = prefs.getString(_dailyDateKey);
    final today = _todayKey();
    if (savedDate == today) {
      _dailyAdRewardCount = prefs.getInt(_dailyCountKey) ?? 0;
    } else {
      _dailyAdRewardCount = 0;
      await prefs.setString(_dailyDateKey, today);
      await prefs.setInt(_dailyCountKey, 0);
    }
  }

  /// VIP durumunu tüm kayıt slotlarında geçerli olacak şekilde kaydeder.
  /// İleride mağaza ödeme doğrulaması (`in_app_purchase` / Shopier / itch.io anahtarı)
  /// tamamlandığında bu metot `true` ile çağrılır.
  Future<void> setVip(bool enabled) async {
    _isVip = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_vipKey, enabled);
  }

  /// Seçilen Gölge Coin paketini hesap geneli bakiyeye ekler (tüm kayıt slotlarında ortaktır).
  ///
  /// NOT: İleride gerçek mağaza satın alma doğrulaması (`in_app_purchase`,
  /// Google Play Billing veya Web için Shopier ödeme callback'i) tamamlandığında
  /// bu metot çağrılarak satın alınan Coin miktarı güvenli şekilde eklenecektir.
  Future<int> buyCoinPackage(int amount) async {
    if (amount <= 0) return _shadowCoins;
    _shadowCoins = (_shadowCoins + amount).clamp(0, 999999999);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_shadowCoinsKey, _shadowCoins);
    return _shadowCoins;
  }

  /// Gölge Coin bakiyesinden düşerek oyun içi temiz TL bakiyesine bozdurma işlemini onaylar.
  /// Yetersiz Coin varsa `false` döner; aksi halde bakiyeyi kaydedip `true` döner.
  Future<bool> spendCoinsForCash(int coinAmount, double tlAmount) async {
    if (coinAmount <= 0 || tlAmount <= 0 || _shadowCoins < coinAmount) {
      return false;
    }
    _shadowCoins = (_shadowCoins - coinAmount).clamp(0, 999999999);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_shadowCoinsKey, _shadowCoins);
    return true;
  }

  /// +1 AP veya +1 Şantaj Dosyası gibi taktiksel takaslar için Coin düşer.
  Future<bool> spendCoins(int coinAmount) async {
    if (coinAmount <= 0 || _shadowCoins < coinAmount) {
      return false;
    }
    _shadowCoins = (_shadowCoins - coinAmount).clamp(0, 999999999);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_shadowCoinsKey, _shadowCoins);
    return true;
  }

  Future<void> _incrementDailyRewardCount() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final savedDate = prefs.getString(_dailyDateKey);
    if (savedDate != today) {
      _dailyAdRewardCount = 1;
      await prefs.setString(_dailyDateKey, today);
    } else {
      _dailyAdRewardCount++;
    }
    await prefs.setInt(_dailyCountKey, _dailyAdRewardCount);
  }

  /// Ödüllü reklam akışını çalıştırır:
  /// - Kullanıcı VIP ise beklemeden anında `onReward()` çalışır.
  /// - VIP değilse 3 saniyelik koyu temalı "Sponsorlu Video Simülasyonu" açılır;
  ///   süre tamamlanınca `onReward()` tetiklenir.
  Future<bool> showRewardedAd({
    required BuildContext context,
    required String rewardTitle,
    required VoidCallback onReward,
  }) async {
    if (_isVip) {
      await _incrementDailyRewardCount();
      onReward();
      return true;
    }

    final completed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RewardedAdSimulationDialog(
        rewardTitle: rewardTitle,
      ),
    );

    if (completed == true) {
      await _incrementDailyRewardCount();
      onReward();
      return true;
    }
    return false;
  }
}

/// VIP olmayan kullanıcılar için 3 saniyelik sponsorlu video simülasyon penceresi.
class _RewardedAdSimulationDialog extends StatefulWidget {
  final String rewardTitle;

  const _RewardedAdSimulationDialog({
    required this.rewardTitle,
  });

  @override
  State<_RewardedAdSimulationDialog> createState() =>
      _RewardedAdSimulationDialogState();
}

class _RewardedAdSimulationDialogState
    extends State<_RewardedAdSimulationDialog> {
  static const int _totalMs = 3000;
  static const int _tickMs = 50;

  Timer? _timer;
  int _elapsedMs = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: _tickMs), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _elapsedMs = (_elapsedMs + _tickMs).clamp(0, _totalMs);
      });
      if (_elapsedMs >= _totalMs) {
        timer.cancel();
        Navigator.of(context).pop(true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_elapsedMs / _totalMs).clamp(0.0, 1.0);
    final remainingSec = ((_totalMs - _elapsedMs) / 1000).ceil().clamp(0, 3);

    return Dialog(
      backgroundColor: const Color(0xFF0E121B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.7),
          width: 1.4,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 370),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.65),
                      ),
                    ),
                    child: const Text(
                      'SPONSORLU VİDEO',
                      style: TextStyle(
                        fontSize: 9.5,
                        letterSpacing: 1.0,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                  ),
                  Text(
                    remainingSec > 0 ? '$remainingSec sn kaldı' : 'Tamamlandı',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF38BDF8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF151B28),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF283247)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFD4AF37),
                          width: 1.4,
                        ),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        size: 30,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Sponsorlu Video Simülasyonu',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ödül: ${widget.rewardTitle}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4ADE80),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: const Color(0xFF232B3B),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFFD4AF37),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'VIP / Destekçi paketiyle tüm ödülleri video beklemeden anında alabilirsin.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
