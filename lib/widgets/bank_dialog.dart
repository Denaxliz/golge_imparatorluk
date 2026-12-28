import 'package:material_ui/material_ui.dart';
import '../core/services/ad_service.dart';
import '../core/utils/money_formatter.dart';
import '../data/models/region_model.dart';
import '../models/bank_models.dart';
import '../models/loan_model.dart';
import '../services/economy_cycle_service.dart';
import '../services/localization_service.dart';
import 'tactile_card.dart';

/// Gölge Banka: Yatırım, Vadeli Mevduat, Faiz, Kredi & Offshore Merkezi.
/// 4 sekmeli (Vadeli, Fonlar, Kredi, Offshore), koyu/altın temalı ve taşma korumalıdır.
class BankDialog extends StatefulWidget {
  final BankStateModel bankState;
  final EconomicCycleInfo economicCycle;
  final List<PropertyModel> ownedProperties;
  final int accountantLevel;
  final bool hasFoundation;
  final int currentWeek;
  final double Function() getBalance;
  final double Function() getDirtyCash;
  final ActiveLoanModel? Function() getLegacyLoan;
  final bool Function(double amount, int weeks, double weeklyRate)
      onOpenDeposit;
  final void Function(DepositAccount deposit) onBreakDeposit;
  final bool Function(BankInvestment fund, double amount) onInvestFund;
  final void Function(BankInvestment fund) onRedeemFund;
  final bool Function(LoanOffer offer, PropertyModel? collateral) onTakeLoan;
  final bool Function(BankLoan loan) onPayOffBankLoan;
  final bool Function() onPayOffLegacyLoan;
  final bool Function({required bool toDeposit}) onOffshoreTransfer;
  final VoidCallback? onOpenCashflow;
  final void Function(double amount)? onEmergencyFundEarned;

  const BankDialog({
    super.key,
    required this.bankState,
    required this.economicCycle,
    required this.ownedProperties,
    required this.accountantLevel,
    required this.hasFoundation,
    this.currentWeek = 1,
    required this.getBalance,
    required this.getDirtyCash,
    required this.getLegacyLoan,
    required this.onOpenDeposit,
    required this.onBreakDeposit,
    required this.onInvestFund,
    required this.onRedeemFund,
    required this.onTakeLoan,
    required this.onPayOffBankLoan,
    required this.onPayOffLegacyLoan,
    required this.onOffshoreTransfer,
    this.onOpenCashflow,
    this.onEmergencyFundEarned,
  });

  static Future<void> show(
    BuildContext context, {
    required BankStateModel bankState,
    required EconomicCycleInfo economicCycle,
    required List<PropertyModel> ownedProperties,
    required int accountantLevel,
    required bool hasFoundation,
    int currentWeek = 1,
    required double Function() getBalance,
    required double Function() getDirtyCash,
    required ActiveLoanModel? Function() getLegacyLoan,
    required bool Function(double amount, int weeks, double weeklyRate)
        onOpenDeposit,
    required void Function(DepositAccount deposit) onBreakDeposit,
    required bool Function(BankInvestment fund, double amount) onInvestFund,
    required void Function(BankInvestment fund) onRedeemFund,
    required bool Function(LoanOffer offer, PropertyModel? collateral)
        onTakeLoan,
    required bool Function(BankLoan loan) onPayOffBankLoan,
    required bool Function() onPayOffLegacyLoan,
    required bool Function({required bool toDeposit}) onOffshoreTransfer,
    VoidCallback? onOpenCashflow,
    void Function(double amount)? onEmergencyFundEarned,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => BankDialog(
        bankState: bankState,
        economicCycle: economicCycle,
        ownedProperties: ownedProperties,
        accountantLevel: accountantLevel,
        hasFoundation: hasFoundation,
        currentWeek: currentWeek,
        getBalance: getBalance,
        getDirtyCash: getDirtyCash,
        getLegacyLoan: getLegacyLoan,
        onOpenDeposit: onOpenDeposit,
        onBreakDeposit: onBreakDeposit,
        onInvestFund: onInvestFund,
        onRedeemFund: onRedeemFund,
        onTakeLoan: onTakeLoan,
        onPayOffBankLoan: onPayOffBankLoan,
        onPayOffLegacyLoan: onPayOffLegacyLoan,
        onOffshoreTransfer: onOffshoreTransfer,
        onOpenCashflow: onOpenCashflow,
        onEmergencyFundEarned: onEmergencyFundEarned,
      ),
    );
  }

  @override
  State<BankDialog> createState() => _BankDialogState();
}

class _BankDialogState extends State<BankDialog> {
  static const List<double> _depositPresets = [2500, 10000, 25000, 50000];

  int _activeTab = 0; // 0: Vadeli, 1: Fonlar, 2: Kredi, 3: Offshore
  late final PageController _pageController;
  double _selectedDepositAmount = 10000.0;
  String? _selectedCollateralId;
  int _remainingAdRewards = AdService.maxDailyRewards;
  bool _isAdBusy = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _activeTab);
    _refreshRemainingAdRewards();
  }

  Future<void> _refreshRemainingAdRewards() async {
    final remaining = await AdService.instance.getRemainingDailyRewards();
    if (!mounted) return;
    setState(() => _remainingAdRewards = remaining);
  }

  static const double _emergencySupportReward = 2500.0;

  double _computeEmergencySupportAmount(double balance) {
    return _emergencySupportReward;
  }

  void _showBankSnackBar(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          backgroundColor:
              isError ? const Color(0xFF7F1D1D) : const Color(0xFF14532D),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _onWatchEmergencyAd(double balance) async {
    if (_isAdBusy) return;
    final remaining = await AdService.instance.getRemainingDailyRewards();
    if (!mounted) return;

    if (remaining <= 0) {
      setState(() => _remainingAdRewards = 0);
      _showBankSnackBar(
        'Günlük acil destek limitiniz doldu (${AdService.maxDailyRewards}/${AdService.maxDailyRewards}). Yarın tekrar deneyin.',
        isError: true,
      );
      return;
    }

    final rewardAmount = _computeEmergencySupportAmount(balance);
    setState(() => _isAdBusy = true);

    await AdService.instance.showRewardedAd(
      onUserEarnedReward: () {
        widget.onEmergencyFundEarned?.call(rewardAmount);
        _refreshRemainingAdRewards();
        if (mounted) {
          setState(() => _isAdBusy = false);
          _showBankSnackBar(
            'Acil Destek Fonu: +${MoneyFormatter.formatTl(rewardAmount)} kasanıza eklendi!',
            isError: false,
          );
        }
      },
      onError: (String errorMessage) {
        _refreshRemainingAdRewards();
        if (mounted) {
          setState(() => _isAdBusy = false);
          _showBankSnackBar(errorMessage, isError: true);
        }
      },
    );
  }

  Widget _buildEmergencySupportCard(double balance) {
    final limitReached = _remainingAdRewards <= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: limitReached
              ? const [Color(0xFF181C26), Color(0xFF141822)]
              : const [Color(0xFF122620), Color(0xFF151C28)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: limitReached
              ? const Color(0xFF333C4F)
              : const Color(0xFF4ADE80).withValues(alpha: 0.6),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: (limitReached
                          ? Colors.white24
                          : const Color(0xFF4ADE80))
                      .withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.play_circle_filled_rounded,
                  size: 18,
                  color:
                      limitReached ? Colors.white38 : const Color(0xFF4ADE80),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Acil Destek Fonu (Reklam İzle)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.4,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ödül: +2.500,00 TL',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.8,
                        color: limitReached
                            ? Colors.white38
                            : const Color(0xFF86EFAC),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          SizedBox(
            height: 34,
            child: ElevatedButton.icon(
              onPressed: _isAdBusy ? null : () => _onWatchEmergencyAd(balance),
              style: ElevatedButton.styleFrom(
                backgroundColor: limitReached
                    ? const Color(0xFF262E3D)
                    : const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF262E3D),
                disabledForegroundColor: Colors.white54,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              icon: Icon(
                limitReached
                    ? Icons.hourglass_disabled_rounded
                    : Icons.ondemand_video_rounded,
                size: 15,
              ),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _isAdBusy
                      ? 'Hazırlanıyor...'
                      : limitReached
                          ? 'Limit Doldu (0/${AdService.maxDailyRewards})'
                          : 'Reklam İzle • +2.500,00 TL (Kalan: $_remainingAdRewards/${AdService.maxDailyRewards})',
                  style: const TextStyle(
                    fontSize: 10.6,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  double get _cycleRateMultiplier {
    switch (widget.economicCycle.type) {
      case EconomicCycleType.goldenAge:
        return 1.15;
      case EconomicCycleType.recession:
        return 0.85;
      case EconomicCycleType.martialLaw:
        return 1.05;
    }
  }

  PropertyModel? get _selectedCollateral {
    if (_selectedCollateralId == null) return null;
    for (final p in widget.ownedProperties) {
      if (p.id == _selectedCollateralId) return p;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final balance = widget.getBalance();
    final dirtyCash = widget.getDirtyCash();
    final bank = widget.bankState;
    final maxH = MediaQuery.sizeOf(context).height * 0.88;

    return Dialog(
      backgroundColor: const Color(0xFF10141D),
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.78),
          width: 1.4,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: maxH.clamp(480.0, 690.0)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ÜST BAŞLIK & KREDİ NOTU ŞERİDİ
            Container(
              padding: const EdgeInsets.fromLTRB(16, 13, 10, 11),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1A1710),
                    Color(0xFF131824),
                    Color(0xFF101924),
                  ],
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFD4AF37).withValues(alpha: 0.65),
                          ),
                        ),
                        child: const Icon(
                          Icons.account_balance_rounded,
                          color: Color(0xFFD4AF37),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.t('bank_title'),
                              style: const TextStyle(
                                fontSize: 12.2,
                                letterSpacing: 1.0,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFD4AF37),
                              ),
                            ),
                            Text(
                              '${loc.tf('bank_cash', {'cash': MoneyFormatter.formatTl(balance)})}${dirtyCash > 0.01 ? " • ${loc.tf('bank_dirty', {'dirty': MoneyFormatter.formatTl(dirtyCash)})}" : ""}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10.4,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, color: Colors.white60),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 5,
                    children: [
                      _topChip(
                        loc.tf('bank_credit_score', {
                          'score': '${bank.creditScore}',
                          'grade': bank.creditGradeLabel,
                        }),
                        bank.creditGradeColor,
                      ),
                      _topChip(
                        loc.tf('bank_cycle', {
                          'cycle': widget.economicCycle.localizedShortTag,
                        }),
                        widget.economicCycle.color,
                      ),
                      _topChip(
                        'Haftalık Limit: ${bank.remainingDepositsAtWeek(widget.currentWeek)}/${BankStateModel.maxDepositsPerWeek}',
                        bank.remainingDepositsAtWeek(widget.currentWeek) > 0
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFFFF6B6B),
                      ),
                      if (bank.deposits.isNotEmpty)
                        _topChip(
                          'Aktif Vadeli: ${bank.deposits.length}',
                          const Color(0xFFD4AF37),
                        ),
                      if (bank.totalDepositedAmount > 0)
                        _topChip(
                          loc.tf('bank_deposit_chip', {
                            'amount': MoneyFormatter.formatTl(
                              bank.totalDepositedAmount,
                            ),
                          }),
                          const Color(0xFF4ADE80),
                        ),
                      if (bank.totalInvestedAmount > 0)
                        _topChip(
                          loc.tf('bank_fund_chip', {
                            'amount': MoneyFormatter.formatTl(
                              bank.totalInvestedAmount,
                            ),
                          }),
                          const Color(0xFF38BDF8),
                        ),
                      if (widget.onOpenCashflow != null)
                        TactileCard(
                          onTap: widget.onOpenCashflow,
                          borderRadius: BorderRadius.circular(6),
                          splashColor:
                              const Color(0xFFD4AF37).withValues(alpha: 0.25),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD4AF37)
                                  .withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFD4AF37)
                                    .withValues(alpha: 0.78),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.receipt_long_rounded,
                                  size: 11,
                                  color: Color(0xFFD4AF37),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  loc.isEnglish
                                      ? 'Balance Sheet'
                                      : 'Haftalık Bilanço',
                                  style: const TextStyle(
                                    fontSize: 9.2,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFFF3E5AB),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // 4 SEKMELİ GEZİNME ÇUBUĞU
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Row(
                children: [
                  _tabButton(0, loc.t('bank_tab_deposit'), Icons.savings_rounded),
                  const SizedBox(width: 6),
                  _tabButton(1, loc.t('bank_tab_funds'), Icons.trending_up_rounded),
                  const SizedBox(width: 6),
                  _tabButton(2, loc.t('bank_tab_loans'), Icons.credit_score_rounded),
                  const SizedBox(width: 6),
                  _tabButton(3, loc.t('bank_tab_offshore'), Icons.public_rounded),
                ],
              ),
            ),

            // AKTİF SEKME İÇERİĞİ (PARMAKLA SAĞA-SOLA KAYDIRILABİLİR PageView)
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  if (_activeTab != index) {
                    setState(() => _activeTab = index);
                  }
                },
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                    child: _buildDepositsTab(balance),
                  ),
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                    child: _buildInvestmentsTab(balance),
                  ),
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                    child: _buildLoansTab(balance),
                  ),
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                    child: _buildOffshoreTab(dirtyCash),
                  ),
                ],
              ),
            ),

            // ALT KAPAT BUTONU
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Color(0xFF333C4F)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(loc.t('close')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(int index, String label, IconData icon) {
    final selected = _activeTab == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _activeTab = index);
          if (_pageController.hasClients) {
            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
            );
          }
        },
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFFD4AF37).withValues(alpha: 0.2)
                : const Color(0xFF151A26),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: selected
                  ? const Color(0xFFD4AF37)
                  : const Color(0xFF283144),
              width: selected ? 1.3 : 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 13,
                color: selected ? const Color(0xFFD4AF37) : Colors.white54,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: selected ? const Color(0xFFD4AF37) : Colors.white70,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// SEKME 1: VADELİ MEVDUAT (2, 4, 8 Hafta + Erken Boz)
  Widget _buildDepositsTab(double balance) {
    final loc = LocalizationService.instance;
    final deposits = widget.bankState.deposits;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.onEmergencyFundEarned != null)
          _buildEmergencySupportCard(balance),
        Text(
          loc.t('bank_select_deposit_amount'),
          style: const TextStyle(
            fontSize: 9.8,
            letterSpacing: 0.9,
            fontWeight: FontWeight.w900,
            color: Color(0xFFD4AF37),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _depositPresets.map((amt) {
            final selected = _selectedDepositAmount == amt;
            return ChoiceChip(
              label: Text(
                MoneyFormatter.formatTl(amt),
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.black : Colors.white70,
                ),
              ),
              selected: selected,
              selectedColor: const Color(0xFFD4AF37),
              backgroundColor: const Color(0xFF151A25),
              side: BorderSide(
                color: selected
                    ? const Color(0xFFD4AF37)
                    : const Color(0xFF2B3446),
              ),
              visualDensity: VisualDensity.compact,
              onSelected: (_) => setState(() => _selectedDepositAmount = amt),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        for (final plan in DepositTermPlan.plans) ...[
          _buildDepositPlanCard(plan, balance),
          const SizedBox(height: 8),
        ],
        if (deposits.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            loc.t('bank_active_deposits'),
            style: const TextStyle(
              fontSize: 9.8,
              letterSpacing: 0.9,
              fontWeight: FontWeight.w900,
              color: Color(0xFF4ADE80),
            ),
          ),
          const SizedBox(height: 7),
          for (final dep in deposits) ...[
            _buildActiveDepositCard(dep),
            const SizedBox(height: 7),
          ],
        ],
      ],
    );
  }

  Widget _buildDepositPlanCard(DepositTermPlan plan, double balance) {
    final effectiveRate = plan.baseWeeklyRate * _cycleRateMultiplier;
    final expectedGain = _selectedDepositAmount * effectiveRate * plan.weeks;
    final totalOut = _selectedDepositAmount + expectedGain;
    final canAfford = balance >= _selectedDepositAmount;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF151925),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: plan.color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  plan.localizedLabel,
                  style: const TextStyle(
                    fontSize: 12.2,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                '${(effectiveRate * 100).toStringAsFixed(1)}%${LocalizationService.instance.perWeekSuffix}',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: plan.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            LocalizationService.instance.tf('bank_est_maturity', {
              'total': MoneyFormatter.formatTl(totalOut),
              'interest': MoneyFormatter.formatTl(expectedGain),
            }),
            style: const TextStyle(fontSize: 10.2, color: Colors.white70),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 32,
            child: Builder(
              builder: (_) {
                final depositsUsed =
                    widget.bankState.depositsUsedAtWeek(widget.currentWeek);
                final limitReached =
                    depositsUsed >= BankStateModel.maxDepositsPerWeek;
                final radarPenalty =
                    widget.bankState.previewDepositRadarPenalty(
                  amount: _selectedDepositAmount,
                  week: widget.currentWeek,
                );
                final enabled = canAfford && !limitReached;
                final estTotal =
                    _selectedDepositAmount * (1.0 + effectiveRate * plan.weeks);
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        enabled ? plan.color : const Color(0xFF232A38),
                    foregroundColor: enabled ? Colors.black : Colors.white38,
                    disabledBackgroundColor: const Color(0xFF232A38),
                    disabledForegroundColor: Colors.white38,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: enabled
                      ? () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: const Color(0xFF131824),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: const Color(0xFFD4AF37)
                                      .withValues(alpha: 0.72),
                                ),
                              ),
                              title: const Text(
                                'Vadeli Hesap Onayı',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFD4AF37),
                                ),
                              ),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tutar: ${MoneyFormatter.formatTl(_selectedDepositAmount)}',
                                    style: const TextStyle(
                                      fontSize: 12.2,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Vade: ${plan.weeks} Hafta',
                                    style: const TextStyle(
                                      fontSize: 11.8,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Tahmini Vade Sonu: ${MoneyFormatter.formatTl(estTotal)}',
                                    style: const TextStyle(
                                      fontSize: 11.8,
                                      color: Color(0xFF4ADE80),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (radarPenalty > 0) ...[
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2B1216),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: const Color(0xFFFF4D4F)
                                              .withValues(alpha: 0.7),
                                        ),
                                      ),
                                      child: Text(
                                        'Uyarı: Bu işlem kaynak takibi nedeniyle Radar\'ı +%${(radarPenalty * 100).round()} artırabilir.',
                                        style: const TextStyle(
                                          fontSize: 10.6,
                                          color: Color(0xFFFFA8A8),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: const Text('Vazgeç'),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFD4AF37),
                                    foregroundColor: Colors.black,
                                  ),
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  child: const Text(
                                    'Onayla',
                                    style: TextStyle(fontWeight: FontWeight.w900),
                                  ),
                                ),
                              ],
                            ),
                          );
                          if (ok == true && mounted) {
                            AppHaptics.medium();
                            if (widget.onOpenDeposit(
                              _selectedDepositAmount,
                              plan.weeks,
                              effectiveRate,
                            )) {
                              setState(() {});
                            }
                          }
                        }
                      : null,
                  child: Text(
                    limitReached
                        ? 'Haftalık Limit Doldu (${BankStateModel.maxDepositsPerWeek}/${BankStateModel.maxDepositsPerWeek})'
                        : (canAfford
                            ? LocalizationService.instance
                                .tf('bank_open_deposit_btn', {
                                'amount': MoneyFormatter.formatTl(
                                  _selectedDepositAmount,
                                ),
                              })
                            : LocalizationService.instance
                                .t('bank_insufficient_balance')),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveDepositCard(DepositAccount dep) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF121F1A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: (dep.isOffshore
                  ? const Color(0xFF38BDF8)
                  : const Color(0xFF4ADE80))
              .withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      MoneyFormatter.formatTl(dep.amount),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (dep.isOffshore)
                      _topChip('OFFSHORE', const Color(0xFF38BDF8)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Kalan: ${dep.remainingWeeks}/${dep.totalWeeks} hf • Vade Sonu: ${MoneyFormatter.formatTl(dep.maturityTotal)}',
                  style: const TextStyle(fontSize: 9.8, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 30,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFF6B6B),
                side: BorderSide(
                  color: const Color(0xFFFF4D4F).withValues(alpha: 0.7),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: const Color(0xFF131824),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: const Color(0xFFFF4D4F).withValues(alpha: 0.72),
                      ),
                    ),
                    title: const Text(
                      'Erken Bozma Onayı',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFF8A8A),
                      ),
                    ),
                    content: const Text(
                      'Erken bozarsanız birikmiş faiz yanacak ve sadece anapara dönecektir. Onaylıyor musunuz?',
                      style: TextStyle(
                        fontSize: 12.2,
                        height: 1.4,
                        color: Colors.white70,
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Vazgeç'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF4D4F),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text(
                          'Boz',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                );
                if (ok == true && mounted) {
                  widget.onBreakDeposit(dep);
                  setState(() {});
                }
              },
              child: Text(
                LocalizationService.instance.t('bank_break_early'),
                style: const TextStyle(fontSize: 9.2, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// SEKME 2: YATIRIM & FONLAR
  Widget _buildInvestmentsTab(double balance) {
    final loc = LocalizationService.instance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          loc.t('bank_invest_title'),
          style: const TextStyle(
            fontSize: 9.8,
            letterSpacing: 0.9,
            fontWeight: FontWeight.w900,
            color: Color(0xFF38BDF8),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          loc.t('bank_invest_cycle_hint'),
          style: const TextStyle(fontSize: 10.2, color: Colors.white60),
        ),
        const SizedBox(height: 10),
        for (final fund in widget.bankState.investments) ...[
          _buildFundCard(fund, balance),
          const SizedBox(height: 9),
        ],
      ],
    );
  }

  Widget _buildFundCard(BankInvestment fund, double balance) {
    final accent = fund.accentColor;
    final can2500 = balance >= 2500.0;
    final can10000 = balance >= 10000.0;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF151925),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: accent.withValues(alpha: fund.hasInvestment ? 0.78 : 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(fund.icon, size: 18, color: accent),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            fund.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        _topChip('Risk: ${fund.riskLevel}', accent),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fund.description,
                      style: const TextStyle(
                        fontSize: 9.8,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ort. Getiri: ~%${(fund.weeklyReturnRate * 100).toStringAsFixed(1)}/hf',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: accent,
                ),
              ),
              Text(
                'Yatırılan: ${MoneyFormatter.formatTl(fund.investedAmount)}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFD4AF37),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 30,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          can2500 ? accent : const Color(0xFF232A38),
                      foregroundColor: can2500 ? Colors.black : Colors.white30,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    onPressed: can2500
                        ? () {
                            if (widget.onInvestFund(fund, 2500.0)) {
                              setState(() {});
                            }
                          }
                        : null,
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '+2.500 TL',
                        style: TextStyle(
                          fontSize: 10.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SizedBox(
                  height: 30,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: can10000
                          ? const Color(0xFFD4AF37)
                          : const Color(0xFF232A38),
                      foregroundColor: can10000 ? Colors.black : Colors.white30,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    onPressed: can10000
                        ? () {
                            if (widget.onInvestFund(fund, 10000.0)) {
                              setState(() {});
                            }
                          }
                        : null,
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '+10.000 TL',
                        style: TextStyle(
                          fontSize: 10.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SizedBox(
                  height: 30,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF4ADE80),
                      disabledForegroundColor: Colors.white24,
                      side: BorderSide(
                        color: fund.hasInvestment
                            ? const Color(0xFF4ADE80).withValues(alpha: 0.7)
                            : const Color(0xFF283144),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    onPressed: fund.hasInvestment
                        ? () {
                            widget.onRedeemFund(fund);
                            setState(() {});
                          }
                        : null,
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Çek (Tümü)',
                        style: TextStyle(
                          fontSize: 10.2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// SEKME 3: KREDİ & TEMİNAT
  Widget _buildLoansTab(double balance) {
    final bank = widget.bankState;
    final legacyLoan = widget.getLegacyLoan();
    final propValue = widget.ownedProperties
        .fold<double>(0.0, (sum, p) => sum + p.price);
    final maxLimit = bank.maxCreditLimit(
      ownedPropertiesCount: widget.ownedProperties.length,
      totalPropertyValue: propValue,
    );
    final currentDebt =
        bank.totalBankLoansDebt + (legacyLoan?.remainingDebt ?? 0.0);
    final remainingLimit = (maxLimit - currentDebt).clamp(0.0, maxLimit);
    final hasAnyActiveLoan = legacyLoan != null || bank.loans.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Kredi Notu & Limit Kartı
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF141925),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: bank.creditGradeColor.withValues(alpha: 0.55),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'KREDİ NOTU: ${bank.creditScore} / 1000',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: bank.creditGradeColor,
                    ),
                  ),
                  Text(
                    bank.creditGradeLabel,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: bank.creditGradeColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (bank.creditScore / 1000.0).clamp(0.0, 1.0),
                  minHeight: 5,
                  backgroundColor: const Color(0xFF0C1018),
                  valueColor:
                      AlwaysStoppedAnimation<Color>(bank.creditGradeColor),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Çekilebilir Limit: ${MoneyFormatter.formatTl(remainingLimit)} / ${MoneyFormatter.formatTl(maxLimit)} (${widget.ownedProperties.length} mülk teminat desteği)',
                style: const TextStyle(fontSize: 9.8, color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Aktif Krediler (varsa)
        if (legacyLoan != null) ...[
          _buildActiveLoanCard(
            title: legacyLoan.title,
            remaining: legacyLoan.remainingDebt,
            weekly: legacyLoan.nextPayment,
            weeksLeft: legacyLoan.remainingWeeks,
            collateralName: null,
            balance: balance,
            onPayOff: () {
              if (widget.onPayOffLegacyLoan()) setState(() {});
            },
          ),
          const SizedBox(height: 8),
        ],
        for (final loan in bank.loans) ...[
          _buildActiveLoanCard(
            title: loan.title,
            remaining: loan.remainingAmount,
            weekly: loan.nextPayment,
            weeksLeft: loan.remainingWeeks,
            collateralName: loan.collateralPropertyTitle,
            balance: balance,
            onPayOff: () {
              if (widget.onPayOffBankLoan(loan)) setState(() {});
            },
          ),
          const SizedBox(height: 8),
        ],

        if (!hasAnyActiveLoan) ...[
          // Opsiyonel Mülk Teminatı Seçici
          if (widget.ownedProperties.isNotEmpty) ...[
            const Text(
              'OPSİYONEL MÜLK TEMİNATI (-%4 FAİZ İNDİRİMİ)',
              style: TextStyle(
                fontSize: 9.4,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w900,
                color: Color(0xFFD4AF37),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 5,
              children: [
                ChoiceChip(
                  label: const Text('Teminatsız', style: TextStyle(fontSize: 10)),
                  selected: _selectedCollateralId == null,
                  selectedColor: const Color(0xFFD4AF37),
                  labelStyle: TextStyle(
                    color: _selectedCollateralId == null
                        ? Colors.black
                        : Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                  backgroundColor: const Color(0xFF151A25),
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) =>
                      setState(() => _selectedCollateralId = null),
                ),
                ...widget.ownedProperties.take(4).map((prop) {
                  final sel = _selectedCollateralId == prop.id;
                  return ChoiceChip(
                    label: Text(prop.title, style: const TextStyle(fontSize: 10)),
                    selected: sel,
                    selectedColor: const Color(0xFF4ADE80),
                    labelStyle: TextStyle(
                      color: sel ? Colors.black : Colors.white70,
                      fontWeight: FontWeight.bold,
                    ),
                    backgroundColor: const Color(0xFF151A25),
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) =>
                        setState(() => _selectedCollateralId = prop.id),
                  );
                }),
              ],
            ),
            const SizedBox(height: 10),
          ],

          for (final offer in LoanOffer.offers) ...[
            _buildLoanOfferCard(offer, remainingLimit),
            const SizedBox(height: 8),
          ],
        ] else
          const Text(
            'Yeni kredi çekebilmek için aktif borcunu kapatmalısın. Zamanında ödenen taksitler kredi notunu yükseltir.',
            style: TextStyle(fontSize: 10.2, color: Colors.white54),
          ),
      ],
    );
  }

  Widget _buildActiveLoanCard({
    required String title,
    required double remaining,
    required double weekly,
    required int weeksLeft,
    required String? collateralName,
    required double balance,
    required VoidCallback onPayOff,
  }) {
    final canPayOff = balance >= remaining;
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1418),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: const Color(0xFFFF4D4F).withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'AKTİF BORÇ: ${title.toUpperCase()}',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: Color(0xFFFF6B6B),
            ),
          ),
          if (collateralName != null)
            Text(
              'Teminat: $collateralName',
              style: const TextStyle(fontSize: 9.8, color: Color(0xFFD4AF37)),
            ),
          const SizedBox(height: 6),
          Text(
            'Kalan: ${MoneyFormatter.formatTl(remaining)} • Taksit: ${MoneyFormatter.formatTl(weekly)}/hf • $weeksLeft hf kaldı',
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10.2,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 32,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: canPayOff
                    ? const Color(0xFF4ADE80)
                    : const Color(0xFF252C3A),
                foregroundColor: canPayOff ? Colors.black : Colors.white38,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: canPayOff ? onPayOff : null,
              icon: const Icon(Icons.check_circle_outline_rounded, size: 15),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  canPayOff
                      ? 'ERKEN KAPAT • ${MoneyFormatter.formatTl(remaining)}'
                      : 'Erken Kapatma İçin Bakiye Yetersiz',
                  style: const TextStyle(
                    fontSize: 10.8,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanOfferCard(LoanOffer offer, double remainingLimit) {
    final collateral = _selectedCollateral;
    final rawRate = offer.interestRate * widget.bankState.interestRateModifier;
    final effectiveRate =
        (rawRate - (collateral != null ? 0.04 : 0.0)).clamp(0.06, 0.40);
    final totalRepay = offer.principal * (1.0 + effectiveRate);
    final weeklyPay = totalRepay / offer.totalWeeks;
    final loanTakenThisWeek = widget.bankState.lastLoanWeek >= widget.currentWeek;
    final withinLimit = !loanTakenThisWeek && offer.principal <= remainingLimit;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF151925),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: offer.accentColor.withValues(alpha: withinLimit ? 0.6 : 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(offer.icon, size: 17, color: offer.accentColor),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  '${offer.title} • ${MoneyFormatter.formatTl(offer.principal)}',
                  style: const TextStyle(
                    fontSize: 12.2,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              _topChip(
                'Faiz %${(effectiveRate * 100).round()}',
                offer.accentColor,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Haftalık Taksit: ${MoneyFormatter.formatTl(weeklyPay)}/hf • ${offer.totalWeeks} Hafta • Toplam: ${MoneyFormatter.formatTl(totalRepay)}',
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 9.8,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 31,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    withinLimit ? offer.accentColor : const Color(0xFF232A38),
                foregroundColor: withinLimit ? Colors.black : Colors.white38,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: withinLimit
                  ? () {
                      if (widget.onTakeLoan(offer, collateral)) {
                        setState(() {});
                      }
                    }
                  : null,
              child: Text(
                loanTakenThisWeek
                    ? 'Bu Hafta Kredi Çekildi ✓'
                    : (withinLimit
                        ? LocalizationService.instance.tf('bank_take_loan_btn', {
                            'amount': MoneyFormatter.formatTl(offer.principal),
                          })
                        : LocalizationService.instance.t('bank_limit_insufficient')),
                style: const TextStyle(
                  fontSize: 10.8,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// SEKME 4: OFFSHORE / AKLAMA ÖZETİ
  Widget _buildOffshoreTab(double dirtyCash) {
    final loc = LocalizationService.instance;
    final feeRate = BankStateModel.offshoreCommissionRate(
      accountantLevel: widget.accountantLevel,
      hasFoundation: widget.hasFoundation,
    );
    final hasDirty = dirtyCash >= 100.0;
    final netTransfer = dirtyCash * (1.0 - feeRate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF121A26),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF38BDF8).withValues(alpha: 0.6),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.public_rounded,
                    size: 18,
                    color: Color(0xFF38BDF8),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      loc.t('bank_offshore_title'),
                      style: const TextStyle(
                        fontSize: 11.5,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF38BDF8),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                loc.t('bank_offshore_desc'),
                style: const TextStyle(
                  fontSize: 10.3,
                  color: Colors.white70,
                  height: 1.38,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 5,
                children: [
                  _topChip(
                    'İzli Para: ${MoneyFormatter.formatTl(dirtyCash)}',
                    const Color(0xFFFB923C),
                  ),
                  _topChip(
                    'Komisyon: %${(feeRate * 100).toStringAsFixed(1)}',
                    const Color(0xFF4ADE80),
                  ),
                  _topChip(
                    'Mali Müşavir: Sv.${widget.accountantLevel}',
                    const Color(0xFFD4AF37),
                  ),
                  _topChip(
                    widget.hasFoundation ? 'Vakıf İndirimi: -%3' : 'Vakıf: Yok',
                    widget.hasFoundation
                        ? const Color(0xFF2DD4BF)
                        : Colors.white54,
                  ),
                ],
              ),
              if (hasDirty) ...[
                const SizedBox(height: 8),
                Text(
                  'Aktarılacak Net Tutar: ${MoneyFormatter.formatTl(netTransfer)}',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF4ADE80),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  hasDirty ? const Color(0xFF38BDF8) : const Color(0xFF232A38),
              foregroundColor: hasDirty ? Colors.black : Colors.white38,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            onPressed: hasDirty
                ? () {
                    if (widget.onOffshoreTransfer(toDeposit: true)) {
                      setState(() {});
                    }
                  }
                : null,
            icon: const Icon(Icons.savings_rounded, size: 16),
            label: Text(
              hasDirty
                  ? loc.tf('bank_offshore_to_dep', {
                      'amount': MoneyFormatter.formatTl(netTransfer),
                    })
                  : loc.t('bank_offshore_no_dirty'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 38,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF4ADE80),
              disabledForegroundColor: Colors.white30,
              side: BorderSide(
                color: hasDirty
                    ? const Color(0xFF4ADE80).withValues(alpha: 0.75)
                    : const Color(0xFF2A3244),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            onPressed: hasDirty
                ? () {
                    if (widget.onOffshoreTransfer(toDeposit: false)) {
                      setState(() {});
                    }
                  }
                : null,
            icon: const Icon(Icons.apartment_rounded, size: 16),
            label: Text(
              hasDirty
                  ? loc.tf('bank_offshore_to_fund', {
                      'amount': MoneyFormatter.formatTl(netTransfer),
                    })
                  : loc.t('bank_offshore_no_fund'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _topChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 0.8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 8.8,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
