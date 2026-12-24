import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/auction_item_model.dart';
import '../services/auction_service.dart';
import 'dialog_cover_banner.dart';

/// Kuzgun Ailesi ve Bozkurt Holding'e karşı canlı teklif artırarak
/// nadir parçalar için kapışılan "GÖLGE MÜZAYEDE" penceresi.
class AuctionDialog extends StatefulWidget {
  final int week;
  final AuctionItemModel item;
  final double currentBalance;
  final int actionPoints;
  final bool alreadyCompletedThisWeek;

  const AuctionDialog({
    super.key,
    required this.week,
    required this.item,
    required this.currentBalance,
    required this.actionPoints,
    this.alreadyCompletedThisWeek = false,
  });

  static Future<AuctionResult?> show(
    BuildContext context, {
    required int week,
    required AuctionItemModel item,
    required double currentBalance,
    required int actionPoints,
    bool alreadyCompletedThisWeek = false,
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
      ),
    );
  }

  @override
  State<AuctionDialog> createState() => _AuctionDialogState();
}

class _AuctionDialogState extends State<AuctionDialog> {
  final AuctionService _service = const AuctionService();
  final Random _random = Random();

  late double _currentBid;
  late double _rivalCeiling;
  String _leadingBidder = 'Açılış Fiyatı';
  int _round = 0;
  bool _isFinished = false;
  bool _playerWon = false;
  final List<String> _bidLog = [];

  @override
  void initState() {
    super.initState();
    _currentBid = widget.item.startingBid;
    _rivalCeiling = _service.rollRivalCeiling(widget.item, _random);
    _bidLog.add(
      'Açık artırma ${MoneyFormatter.formatTl(_currentBid)} ile başladı.',
    );
  }

  void _placePlayerBid(double increment) {
    if (_isFinished || widget.alreadyCompletedThisWeek) return;
    final nextBid = _leadingBidder == 'Açılış Fiyatı'
        ? _currentBid
        : _currentBid + increment;

    if (widget.currentBalance < nextBid) return;

    setState(() {
      _round++;
      _currentBid = nextBid;
      _leadingBidder = 'Sen';
      _bidLog.insert(0, 'Sen: ${MoneyFormatter.formatTl(nextBid)} teklif verdin.');

      // Rakipler tavan bütçelerini aşmadıysa karşı teklif verir; aştıysa çekilir!
      final rivalRaise = (increment >= 1500 ? 1000.0 : 500.0);
      final rivalNext = _currentBid + rivalRaise;
      final rivalName = _service.rivalNameForRound(_round);

      if (rivalNext <= _rivalCeiling && _round < 5) {
        _currentBid = rivalNext;
        _leadingBidder = rivalName;
        _bidLog.insert(
          0,
          '$rivalName teklifi ${MoneyFormatter.formatTl(rivalNext)} seviyesine çıkardı!',
        );
      } else {
        _isFinished = true;
        _playerWon = true;
        _bidLog.insert(
          0,
          'Kuzgun Ailesi ve Bozkurt Holding çekildi — SATILDI! Parça senin!',
        );
      }
    });
  }

  void _withdraw() {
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
    final minBigBid =
        _leadingBidder == 'Açılış Fiyatı' ? _currentBid : _currentBid + 1500.0;
    final hasAp = widget.actionPoints > 0;
    final canSmall = hasAp &&
        !widget.alreadyCompletedThisWeek &&
        !_isFinished &&
        widget.currentBalance >= minSmallBid;
    final canBig = hasAp &&
        !widget.alreadyCompletedThisWeek &&
        !_isFinished &&
        widget.currentBalance >= minBigBid;

    return Dialog(
      backgroundColor: const Color(0xFF10131C),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: accent.withValues(alpha: 0.78), width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 440,
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: SingleChildScrollView(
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
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Nadir Parça Kartı
                    Container(
                      padding: const EdgeInsets.all(12),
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
                              fontSize: 11.5,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              'ÖDÜL: ${item.rewardSummary}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Güncel Teklif Göstergesi
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131722),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF283145)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'GÜNCEL TEKLİF',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.white54,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                MoneyFormatter.formatTl(_currentBid),
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFD4AF37),
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'ÖNDEKİ TEKLİFÇİ',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.white54,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _leadingBidder,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: _leadingBidder == 'Sen'
                                      ? const Color(0xFF4ADE80)
                                      : const Color(0xFFFF6B6B),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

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
                                  fontSize: 10.5,
                                  color: line.contains('SATILDI')
                                      ? const Color(0xFF4ADE80)
                                      : Colors.white70,
                                  fontWeight: line.contains('SATILDI')
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    if (widget.alreadyCompletedThisWeek) ...[
                      const Text(
                        'Bu haftanın Gölge Müzayedesi zaten sonuçlandı. Yeni açık artırma 4 hafta sonra!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11.5, color: Colors.white60),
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
                        onPressed: () => Navigator.of(context).pop(
                          AuctionResult(
                            playerWon: true,
                            item: item,
                            finalBid: _currentBid,
                            winnerName: 'Sen',
                          ),
                        ),
                        icon: const Icon(Icons.verified_rounded, size: 17),
                        label: Text(
                          'PARÇAYI TESLİM AL • ${MoneyFormatter.formatTl(_currentBid)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: canSmall
                                    ? const Color(0xFFD4AF37)
                                    : const Color(0xFF252C3A),
                                foregroundColor:
                                    canSmall ? Colors.black : Colors.white38,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9),
                                ),
                              ),
                              onPressed:
                                  canSmall ? () => _placePlayerBid(500.0) : null,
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
                                padding:
                                    const EdgeInsets.symmetric(vertical: 11),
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
      ),
    );
  }
}
