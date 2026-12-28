import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/auction_item_model.dart';
import '../services/auction_service.dart';
import 'dialog_cover_banner.dart';
import 'tactile_card.dart';

/// Kuzgun Ailesi ve Bozkurt Holding'e karşı canlı teklif artırarak,
/// 10 saniye geri sayım, tokmak vuruşu ve "SATILDI!" / "KAZANDIN!" damgasıyla
/// nadir parçalar için kapışılan "GÖLGE MÜZAYEDE" penceresi.
class AuctionDialog extends StatefulWidget {
  final int week;
  final AuctionItemModel item;
  final double currentBalance;
  final int actionPoints;
  final bool alreadyCompletedThisWeek;
  final bool canClaimAdAp;
  final Future<bool> Function()? onClaimAdAp;

  const AuctionDialog({
    super.key,
    required this.week,
    required this.item,
    required this.currentBalance,
    required this.actionPoints,
    this.alreadyCompletedThisWeek = false,
    this.canClaimAdAp = false,
    this.onClaimAdAp,
  });

  static Future<AuctionResult?> show(
    BuildContext context, {
    required int week,
    required AuctionItemModel item,
    required double currentBalance,
    required int actionPoints,
    bool alreadyCompletedThisWeek = false,
    bool canClaimAdAp = false,
    Future<bool> Function()? onClaimAdAp,
  }) {
    return showDialog<AuctionResult>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AuctionDialog(
        week: week,
        item: item,
        currentBalance: currentBalance,
        actionPoints: actionPoints,
        alreadyCompletedThisWeek: alreadyCompletedThisWeek,
        canClaimAdAp: canClaimAdAp,
        onClaimAdAp: onClaimAdAp,
      ),
    );
  }

  @override
  State<AuctionDialog> createState() => _AuctionDialogState();
}

class _AuctionDialogState extends State<AuctionDialog>
    with TickerProviderStateMixin {
  static const int _turnDurationSeconds = 10;

  final AuctionService _service = const AuctionService();
  final Random _random = Random();

  late final AnimationController _gavelController;
  late final Animation<double> _gavelAngle;

  late final AnimationController _stampController;
  late final Animation<double> _stampScale;
  late int _actionPoints;
  bool _isClaimingAp = false;
  bool _adApUsedInSession = false;
  late final Animation<double> _stampOpacity;

  late double _currentBid;
  late double _rivalCeiling;
  String _leadingBidder = 'Açılış Fiyatı';
  int _round = 0;
  int _secondsLeft = _turnDurationSeconds;
  bool _isRivalThinking = false;
  bool _isFinished = false;
  bool _playerWon = false;
  Timer? _countdownTimer;
  Timer? _rivalResponseTimer;
  final List<String> _bidLog = [];

  @override
  void initState() {
    super.initState();
    _currentBid = widget.item.startingBid;
    _rivalCeiling = _service.rollRivalCeiling(widget.item, _random);
    _bidLog.add(
      'Açık artırma ${MoneyFormatter.formatTl(_currentBid)} ile başladı.',
    );

    // Tokmak vuruş animasyonu (yukarı kalk -> sert in -> hafif sekme)
    _gavelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _gavelAngle = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: -0.68)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -0.68, end: 0.22)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 32,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.22, end: -0.06)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 18,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -0.06, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
    ]).animate(_gavelController);

    // Bitiş damgası animasyonu ("SATILDI!" / "KAZANDIN!")
    _stampController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _stampScale = Tween<double>(begin: 2.35, end: 1.0).animate(
      CurvedAnimation(parent: _stampController, curve: Curves.easeOutBack),
    );
    _actionPoints = widget.actionPoints;
    _stampOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _stampController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
      ),
    );

    if (!widget.alreadyCompletedThisWeek) {
      _startOrResetCountdown();
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _rivalResponseTimer?.cancel();
    _gavelController.dispose();
    _stampController.dispose();
    super.dispose();
  }

  void _triggerGavelStrike({bool heavy = false}) {
    if (heavy) {
      AppHaptics.medium();
    } else {
      AppHaptics.light();
    }
    _gavelController.forward(from: 0.0);
  }

  void _startOrResetCountdown() {
    _countdownTimer?.cancel();
    if (_isFinished || widget.alreadyCompletedThisWeek) return;

    setState(() => _secondsLeft = _turnDurationSeconds);

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isFinished) {
        timer.cancel();
        return;
      }
      if (_isRivalThinking) return;

      if (_secondsLeft <= 1) {
        timer.cancel();
        _handleTimeout();
      } else {
        setState(() => _secondsLeft--);
        if (_secondsLeft <= 3) {
          AppHaptics.light();
        }
      }
    });
  }

  void _finishAuction({
    required bool playerWon,
    required String winnerName,
    required String logLine,
  }) {
    _countdownTimer?.cancel();
    _rivalResponseTimer?.cancel();
    if (!mounted || _isFinished) return;

    setState(() {
      _isRivalThinking = false;
      _isFinished = true;
      _playerWon = playerWon;
      _leadingBidder = winnerName;
      _secondsLeft = 0;
      _bidLog.insert(0, logLine);
    });

    _triggerGavelStrike(heavy: true);
    _stampController.forward(from: 0.0);
  }

  void _handleTimeout() {
    if (_leadingBidder == 'Sen') {
      _finishAuction(
        playerWon: true,
        winnerName: 'Sen',
        logLine: 'Süre doldu! Rakip teklif gelmedi — KAZANDIN! Parça senin!',
      );
    } else {
      final winner = _leadingBidder == 'Açılış Fiyatı'
          ? _service.rivalNameForRound(_round + 1)
          : _leadingBidder;
      _finishAuction(
        playerWon: false,
        winnerName: winner,
        logLine:
            'Süre doldu! Parça ${MoneyFormatter.formatTl(_currentBid)} bedelle $winner tarafına SATILDI!',
      );
    }
  }

  void _placePlayerBid(double increment) {
    if (_isFinished || widget.alreadyCompletedThisWeek || _isRivalThinking) {
      return;
    }
    final nextBid = (_leadingBidder == 'Açılış Fiyatı' && increment < 1500.0)
        ? _currentBid
        : _currentBid + increment;

    if (widget.currentBalance < nextBid) return;

    _countdownTimer?.cancel();
    _rivalResponseTimer?.cancel();

    setState(() {
      _round++;
      _currentBid = nextBid;
      _leadingBidder = 'Sen';
      _isRivalThinking = true;
      _secondsLeft = _turnDurationSeconds;
      _bidLog.insert(
        0,
        'Sen: ${MoneyFormatter.formatTl(nextBid)} teklif verdin.',
      );
    });
    _triggerGavelStrike(heavy: false);

    // Kısa dramatik bekleme sonrası rakip karşı teklif verir veya çekilir
    final rivalRaise = increment >= 1500 ? 1000.0 : 500.0;
    final rivalNext = _currentBid + rivalRaise;
    final rivalName = _service.rivalNameForRound(_round);

    _rivalResponseTimer = Timer(const Duration(milliseconds: 850), () {
      if (!mounted || _isFinished) return;

      if (rivalNext <= _rivalCeiling && _round < 5) {
        setState(() {
          _isRivalThinking = false;
          _currentBid = rivalNext;
          _leadingBidder = rivalName;
          _bidLog.insert(
            0,
            '$rivalName teklifi ${MoneyFormatter.formatTl(rivalNext)} seviyesine çıkardı!',
          );
        });
        _triggerGavelStrike(heavy: false);
        _startOrResetCountdown();
      } else {
        _finishAuction(
          playerWon: true,
          winnerName: 'Sen',
          logLine:
              'Kuzgun Ailesi ve Bozkurt Holding çekildi — SATILDI! Parça senin!',
        );
      }
    });
  }

  void _withdraw() {
    _countdownTimer?.cancel();
    _rivalResponseTimer?.cancel();

    if (_isFinished) {
      Navigator.of(context).pop(
        AuctionResult(
          playerWon: _playerWon,
          item: widget.item,
          finalBid: _currentBid,
          winnerName: _leadingBidder,
        ),
      );
      return;
    }

    final winner = _leadingBidder == 'Sen' || _leadingBidder == 'Açılış Fiyatı'
        ? 'Bozkurt Holding'
        : _leadingBidder;
    Navigator.of(context).pop(
      AuctionResult(
        playerWon: false,
        item: widget.item,
        finalBid: _currentBid,
        winnerName: winner,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final accent = item.accentColor;
    final minSmallBid =
        _leadingBidder == 'Açılış Fiyatı' ? _currentBid : _currentBid + 500.0;
    final minBigBid = _currentBid + 1500.0;
    final hasAp = _actionPoints > 0;
    final canClaimApNow = !hasAp &&
        widget.canClaimAdAp &&
        !_adApUsedInSession &&
        widget.onClaimAdAp != null;
    final canBidBase = hasAp &&
        !widget.alreadyCompletedThisWeek &&
        !_isFinished &&
        !_isRivalThinking;
    final canSmall = canBidBase && widget.currentBalance >= minSmallBid;
    final canBig = canBidBase && widget.currentBalance >= minBigBid;
    final isUrgent =
        !widget.alreadyCompletedThisWeek && !_isFinished && _secondsLeft <= 3;

    return Dialog(
      backgroundColor: const Color(0xFF10131C),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: (isUrgent ? const Color(0xFFFF4D4F) : accent)
              .withValues(alpha: 0.82),
          width: isUrgent ? 1.8 : 1.5,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 440,
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DialogCoverBanner(
                    imagePath: FeatureCoverAssets.auction,
                    badgeText: 'GÖLGE MÜZAYEDE',
                    rightBadgeText: 'HAFTA ${widget.week}',
                    title: item.title,
                    subtitle: 'Kuzgun Ailesi ve Bozkurt Holding salonda',
                    accentColor: accent,
                    fallbackIcon: Icons.gavel_rounded,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Nadir Parça Kartı
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B28),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.subtitle,
                                style: const TextStyle(
                                  fontSize: 11.2,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Text(
                                  'ÖDÜL: ${item.rewardSummary}',
                                  style: TextStyle(
                                    fontSize: 10.8,
                                    fontWeight: FontWeight.w800,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Güncel Teklif + Animasyonlu Tokmak + 10 Saniye Sayaç
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: isUrgent
                                ? const Color(0xFF261217)
                                : const Color(0xFF131722),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: isUrgent
                                  ? const Color(0xFFFF4D4F)
                                  : const Color(0xFF283145),
                              width: isUrgent ? 1.4 : 1.0,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  // Animasyonlu Tokmak İkonu
                                  AnimatedBuilder(
                                    animation: _gavelAngle,
                                    builder: (_, child) => Transform.rotate(
                                      angle: _gavelAngle.value,
                                      alignment: Alignment.bottomRight,
                                      child: child,
                                    ),
                                    child: Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD4AF37)
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(9),
                                        border: Border.all(
                                          color: const Color(0xFFD4AF37)
                                              .withValues(alpha: 0.55),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.gavel_rounded,
                                        size: 18,
                                        color: Color(0xFFD4AF37),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'GÜNCEL TEKLİF',
                                          style: TextStyle(
                                            fontSize: 8.8,
                                            color: Colors.white54,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          MoneyFormatter.formatTl(_currentBid),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFFD4AF37),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!widget.alreadyCompletedThisWeek &&
                                      !_isFinished)
                                    AnimatedScale(
                                      scale: isUrgent ? 1.14 : 1.0,
                                      duration:
                                          const Duration(milliseconds: 220),
                                      curve: Curves.easeOutBack,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: (isUrgent
                                                  ? const Color(0xFFFF4D4F)
                                                  : const Color(0xFF38BDF8))
                                              .withValues(alpha: 0.20),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: isUrgent
                                                ? const Color(0xFFFF4D4F)
                                                : const Color(0xFF38BDF8),
                                            width: isUrgent ? 1.4 : 1.0,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.timer_rounded,
                                              size: 13,
                                              color: isUrgent
                                                  ? const Color(0xFFFF6B6B)
                                                  : const Color(0xFF7DD3FC),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              _isRivalThinking
                                                  ? '...'
                                                  : '${_secondsLeft}s',
                                              style: TextStyle(
                                                fontFamily: 'monospace',
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w900,
                                                color: isUrgent
                                                    ? const Color(0xFFFF6B6B)
                                                    : Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              // İlerleme çubuğu (10 saniyeden geriye)
                              if (!widget.alreadyCompletedThisWeek &&
                                  !_isFinished) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: (_secondsLeft / _turnDurationSeconds)
                                        .clamp(0.0, 1.0),
                                    minHeight: 4.5,
                                    backgroundColor: const Color(0xFF1F2533),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      isUrgent
                                          ? const Color(0xFFFF4D4F)
                                          : const Color(0xFFD4AF37),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 7),
                              ],
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _isRivalThinking
                                        ? 'Rakipler değerlendiriyor...'
                                        : 'Öndeki Teklifçi:',
                                    style: const TextStyle(
                                      fontSize: 9.8,
                                      color: Colors.white54,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      _leadingBidder,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.8,
                                        fontWeight: FontWeight.w900,
                                        color: _leadingBidder == 'Sen'
                                            ? const Color(0xFF4ADE80)
                                            : const Color(0xFFFF6B6B),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 9),

                        // Canlı Müzayede Akışı
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D1018),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: const Color(0xFF232A38)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final line in _bidLog.take(4))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    '• $line',
                                    style: TextStyle(
                                      fontSize: 10.3,
                                      color: (line.contains('SATILDI') ||
                                              line.contains('KAZANDIN'))
                                          ? (_playerWon
                                              ? const Color(0xFF4ADE80)
                                              : const Color(0xFFFF8A8A))
                                          : Colors.white70,
                                      fontWeight: (line.contains('SATILDI') ||
                                              line.contains('KAZANDIN'))
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        if (widget.alreadyCompletedThisWeek) ...[
                          const Text(
                            'Bu haftanın Gölge Müzayedesi zaten sonuçlandı. Yeni açık artırma 4 hafta sonra!',
                            textAlign: TextAlign.center,
                            style:
                                TextStyle(fontSize: 11.5, color: Colors.white60),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(null),
                            child: const Text('Kapat'),
                          ),
                        ] else if (_isFinished && _playerWon) ...[
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4ADE80),
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              AppHaptics.medium();
                              Navigator.of(context).pop(
                                AuctionResult(
                                  playerWon: true,
                                  item: item,
                                  finalBid: _currentBid,
                                  winnerName: 'Sen',
                                ),
                              );
                            },
                            icon: const Icon(Icons.verified_rounded, size: 17),
                            label: Text(
                              'PARÇAYI TESLİM AL • ${MoneyFormatter.formatTl(_currentBid)}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ] else if (_isFinished && !_playerWon) ...[
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF4D4F),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: _withdraw,
                            icon: const Icon(Icons.close_rounded, size: 17),
                            label: Text(
                              'SONUCU KAPAT ($_leadingBidder)',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ] else ...[
                          if (!hasAp) ...[
                            Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: canClaimApNow
                                    ? const Color(0xFF102430)
                                    : const Color(0xFF24171A),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: canClaimApNow
                                      ? const Color(0xFF38BDF8)
                                          .withValues(alpha: 0.7)
                                      : const Color(0xFFFF6B6B)
                                          .withValues(alpha: 0.55),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    canClaimApNow
                                        ? Icons.bolt_rounded
                                        : Icons.info_outline_rounded,
                                    size: 16,
                                    color: canClaimApNow
                                        ? const Color(0xFF38BDF8)
                                        : const Color(0xFFFF8A8A),
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      canClaimApNow
                                          ? 'AP bitti! Müzayededen çıkmadan +1 AP alabilirsin.'
                                          : 'AP 0 — Bu hafta ek AP hakkı kullanıldı. Hafta Atla ile AP yenilenir.',
                                      style: TextStyle(
                                        fontSize: 10.3,
                                        color: canClaimApNow
                                            ? Colors.white
                                            : const Color(0xFFFFB4B4),
                                      ),
                                    ),
                                  ),
                                  if (canClaimApNow) ...[
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      height: 29,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF38BDF8),
                                          foregroundColor: Colors.black,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(7),
                                          ),
                                        ),
                                        onPressed: _isClaimingAp
                                            ? null
                                            : () async {
                                                setState(
                                                  () => _isClaimingAp = true,
                                                );
                                                _countdownTimer?.cancel();
                                                bool granted = false;
                                                try {
                                                  granted = await widget
                                                      .onClaimAdAp!();
                                                } finally {
                                                  if (mounted) {
                                                    setState(() {
                                                      _isClaimingAp = false;
                                                      if (granted) {
                                                        _actionPoints++;
                                                        _adApUsedInSession =
                                                            true;
                                                      }
                                                    });
                                                    if (!_isFinished) {
                                                      _startOrResetCountdown();
                                                    }
                                                  }
                                                }
                                              },
                                        icon: const Icon(
                                          Icons.ondemand_video_rounded,
                                          size: 13,
                                        ),
                                        label: Text(
                                          _isClaimingAp
                                              ? '...'
                                              : '+1 AP (Video)',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: canSmall
                                        ? const Color(0xFFD4AF37)
                                        : const Color(0xFF252C3A),
                                    foregroundColor: canSmall
                                        ? Colors.black
                                        : Colors.white38,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                  ),
                                  onPressed: canSmall
                                      ? () => _placePlayerBid(500.0)
                                      : null,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      !hasAp
                                          ? '1 AP Gerekir'
                                          : (_leadingBidder == 'Açılış Fiyatı'
                                              ? 'Teklif (1 AP): ${MoneyFormatter.formatTl(minSmallBid)}'
                                              : '+500 TL (${MoneyFormatter.formatTl(minSmallBid)})'),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: canBig
                                        ? const Color(0xFF38BDF8)
                                        : const Color(0xFF252C3A),
                                    foregroundColor:
                                        canBig ? Colors.black : Colors.white38,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                  ),
                                  onPressed: canBig
                                      ? () => _placePlayerBid(1500.0)
                                      : null,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '+1.500 TL (${MoneyFormatter.formatTl(minBigBid)})',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white70,
                              side: const BorderSide(color: Color(0xFF31394D)),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                            onPressed: _withdraw,
                            child: const Text('Çekil / Salondan Ayrıl'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Müzayede Bitiş Damgası ("KAZANDIN!" / "SATILDI!")
            if (_isFinished)
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _stampController,
                  builder: (_, child) => Opacity(
                    opacity: _stampOpacity.value,
                    child: Transform.scale(
                      scale: _stampScale.value,
                      child: child,
                    ),
                  ),
                  child: Transform.rotate(
                    angle: -0.17,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A0D13).withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _playerWon
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFFF4D4F),
                          width: 3.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (_playerWon
                                    ? const Color(0xFF4ADE80)
                                    : const Color(0xFFFF4D4F))
                                .withValues(alpha: 0.45),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _playerWon ? 'KAZANDIN!' : 'SATILDI!',
                            style: TextStyle(
                              fontSize: 28,
                              letterSpacing: 3.0,
                              fontWeight: FontWeight.w900,
                              color: _playerWon
                                  ? const Color(0xFF4ADE80)
                                  : const Color(0xFFFF4D4F),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _playerWon
                                ? 'SATILDI • ${MoneyFormatter.formatTl(_currentBid)}'
                                : _leadingBidder.toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              letterSpacing: 1.1,
                              fontWeight: FontWeight.w900,
                              color: _playerWon
                                  ? const Color(0xFFF3E5AB)
                                  : const Color(0xFFFFA3A3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
