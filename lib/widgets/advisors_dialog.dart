import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../models/advisor_model.dart';
import '../services/localization_service.dart';
import 'tactile_card.dart';

/// Kurmay ekibi üzerinde yapılabilecek eylem türleri.
enum AdvisorActionType {
  hire,
  promote,
  giveBonus,
  fire,
}

/// Gölge Kurmaylar Ekibi yönetim penceresi (kiralama, Sv.1-5 terfi, ikramiye ve sadakat takibi).
class AdvisorsDialog extends StatefulWidget {
  final List<AdvisorModel> advisors;
  final double currentBalance;
  final double Function()? getBalance;
  final FutureOr<void> Function(AdvisorModel advisor, AdvisorActionType action)
      onAction;

  const AdvisorsDialog({
    super.key,
    required this.advisors,
    required this.currentBalance,
    this.getBalance,
    required this.onAction,
  });

  static Future<void> show(
    BuildContext context, {
    required List<AdvisorModel> advisors,
    required double currentBalance,
    double Function()? getBalance,
    required FutureOr<void> Function(
      AdvisorModel advisor,
      AdvisorActionType action,
    ) onAction,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AdvisorsDialog(
        advisors: advisors,
        currentBalance: currentBalance,
        getBalance: getBalance,
        onAction: onAction,
      ),
    );
  }

  @override
  State<AdvisorsDialog> createState() => _AdvisorsDialogState();
}

class _AdvisorsDialogState extends State<AdvisorsDialog> {
  late double _balance;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _balance = widget.currentBalance;
  }

  Future<void> _trigger(AdvisorModel advisor, AdvisorActionType action) async {
    if (_isProcessing) return;
    if (action == AdvisorActionType.hire && advisor.isHired) return;
    if (action == AdvisorActionType.promote && !advisor.canPromote) return;

    double cost = 0.0;
    if (action == AdvisorActionType.hire) cost = advisor.hireCost;
    if (action == AdvisorActionType.promote) cost = advisor.promoteCost;
    if (action == AdvisorActionType.giveBonus) cost = advisor.bonusCost;
    final currentBal = widget.getBalance?.call() ?? _balance;
    if (currentBal < cost) return;

    if (action == AdvisorActionType.hire || action == AdvisorActionType.promote) {
      AppHaptics.medium();
    } else {
      AppHaptics.light();
    }

    setState(() => _isProcessing = true);
    try {
      await widget.onAction(advisor, action);
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          if (widget.getBalance != null) {
            _balance = widget.getBalance!();
          }
        });
      } else {
        _isProcessing = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final en = loc.isEnglish;
    final hiredCount = widget.advisors.where((a) => a.isHired).length;
    final totalSalary = widget.advisors.fold<double>(
      0.0,
      (sum, a) => sum + a.weeklySalary,
    );

    return Dialog(
      backgroundColor: const Color(0xFF10131C),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.75),
          width: 1.4,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 650),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: BoxDecoration(
                color: const Color(0xFF161B28),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.military_tech_rounded,
                    size: 22,
                    color: Color(0xFFD4AF37),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          en ? 'SHADOW ADVISOR COUNCIL' : 'GÖLGE KURMAYLAR EKİBİ',
                          style: const TextStyle(
                            fontSize: 13,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                        Text(
                          en
                              ? 'Active: $hiredCount/4 • Salary: ${MoneyFormatter.formatTl(totalSalary)}/wk • Loyalty <30% leak risk!'
                              : 'Aktif: $hiredCount/4 • Maaş: ${MoneyFormatter.formatTl(totalSalary)}/hf • Sadakat <%30 sızıntı riski!',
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
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    for (int i = 0; i < widget.advisors.length; i++) ...[
                      _buildAdvisorCard(widget.advisors[i]),
                      if (i < widget.advisors.length - 1)
                        const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Color(0xFF31394D)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(en ? 'Close' : 'Kapat'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPortraitBox(AdvisorModel adv) {
    final accent = adv.accentColor;
    final fallbackBox = Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(adv.icon, size: 22, color: accent),
    );

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: adv.hasLeakRisk
              ? const Color(0xFFFF4D4F)
              : accent.withValues(alpha: adv.isHired ? 0.85 : 0.45),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.14),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Image.asset(
          adv.imagePath,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (_, _, _) => fallbackBox,
        ),
      ),
    );
  }

  String _localizedRoleTitle(AdvisorModel adv, bool en) {
    if (!en) return adv.roleTitle;
    switch (adv.role) {
      case AdvisorRole.accountant:
        return 'Financial Advisor';
      case AdvisorRole.mediaMogul:
        return 'Media Mogul';
      case AdvisorRole.legalMole:
        return 'Legal / Police Mole';
      case AdvisorRole.logisticsChief:
        return 'Logistics Chief';
    }
  }

  String _localizedDescription(AdvisorModel adv, bool en) {
    if (!en) return adv.isHired ? adv.currentEffectText : adv.perkTemplate;
    if (!adv.isHired) {
      switch (adv.role) {
        case AdvisorRole.accountant:
          return 'Expands laundering capacity and reduces commission fees.';
        case AdvisorRole.mediaMogul:
          return 'Suppresses weekly Radar gain and grants Prestige each week.';
        case AdvisorRole.legalMole:
          return 'Reduces crisis penalties and shortens potential prison time.';
        case AdvisorRole.logisticsChief:
          return 'Boosts weekly income of all active properties per level.';
      }
    }
    switch (adv.role) {
      case AdvisorRole.accountant:
        final capPct = adv.level * 18;
        final feePct = (10 - adv.level).clamp(5, 10);
        return 'Laundering +$capPct% • Laundering fee $feePct%';
      case AdvisorRole.mediaMogul:
        final radarCut = (adv.level * 3).clamp(0, 15);
        final prestige = adv.level * 3;
        return 'Radar gain -$radarCut% (max 15%) • +$prestige Prestige/wk';
      case AdvisorRole.legalMole:
        final cutWeeks = adv.level >= 3 ? 2 : 1;
        final crisisCut = adv.level * 4;
        return 'Crisis penalty -$crisisCut% • Prison -$cutWeeks wk';
      case AdvisorRole.logisticsChief:
        final incPct = adv.level * 4;
        return 'All property income +$incPct% (max +20%)';
    }
  }

  Widget _buildAdvisorCard(AdvisorModel adv) {
    final en = LocalizationService.instance.isEnglish;
    final accent = adv.accentColor;
    final roleTitle = _localizedRoleTitle(adv, en);
    final loyaltyPct = adv.loyalty.round();
    final loyaltyColor = adv.hasLeakRisk
        ? const Color(0xFFFF4D4F)
        : (adv.loyalty < 60
            ? const Color(0xFFF59E0B)
            : const Color(0xFF4ADE80));

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: adv.hasLeakRisk
            ? const Color(0xFF231319)
            : const Color(0xFF151925),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: adv.hasLeakRisk
              ? const Color(0xFFFF4D4F)
              : (adv.isHired
                  ? accent.withValues(alpha: 0.72)
                  : const Color(0xFF273042)),
          width: adv.isHired ? 1.3 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _buildPortraitBox(adv),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            adv.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            adv.isHired
                                ? '${en ? "Lv" : "Sv"}.${adv.level}/${AdvisorModel.maxLevel}'
                                : roleTitle.toUpperCase(),
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$roleTitle • ${en ? "Salary" : "Maaş"}: ${MoneyFormatter.formatTl(adv.isHired ? adv.weeklySalary : adv.baseWeeklySalary)}/${en ? "wk" : "hf"}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            _localizedDescription(adv, en),
            style: TextStyle(
              fontSize: 10.5,
              color: adv.isHired ? accent : Colors.white70,
              fontWeight: adv.isHired ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          if (adv.isHired) ...[
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  en ? 'Loyalty: $loyaltyPct%' : 'Sadakat: %$loyaltyPct',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: loyaltyColor,
                  ),
                ),
                if (adv.hasLeakRisk)
                  Text(
                    en ? 'LEAK RISK TO KUZGUN!' : 'KUZGUN\'A SIZINTI RİSKİ!',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFF4D4F),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (adv.loyalty / 100.0).clamp(0.0, 1.0),
                minHeight: 5,
                backgroundColor: const Color(0xFF232B3A),
                valueColor: AlwaysStoppedAnimation<Color>(loyaltyColor),
              ),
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
                            (adv.canPromote && _balance >= adv.promoteCost)
                                ? accent
                                : const Color(0xFF252C3A),
                        foregroundColor:
                            (adv.canPromote && _balance >= adv.promoteCost)
                                ? Colors.black
                                : Colors.white38,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      onPressed:
                          (adv.canPromote && _balance >= adv.promoteCost)
                              ? () => _trigger(adv, AdvisorActionType.promote)
                              : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          adv.canPromote
                              ? '${en ? "Promote" : "Terfi"} • ${MoneyFormatter.formatTl(adv.promoteCost)}'
                              : (en ? 'Max Lv.5' : 'Maks. Sv.5'),
                          style: const TextStyle(
                            fontSize: 10,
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
                        side: BorderSide(
                          color: const Color(0xFF4ADE80).withValues(alpha: 0.7),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      onPressed: (adv.loyalty < 99 && _balance >= adv.bonusCost)
                          ? () => _trigger(adv, AdvisorActionType.giveBonus)
                          : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${en ? "Bonus" : "İkramiye"} • ${MoneyFormatter.formatTl(adv.bonusCost)}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  height: 30,
                  width: 34,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFF6B6B),
                      side: BorderSide(
                        color: const Color(0xFFFF4D4F).withValues(alpha: 0.6),
                      ),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    onPressed: () => _trigger(adv, AdvisorActionType.fire),
                    child: const Icon(Icons.close_rounded, size: 15),
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 32,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _balance >= adv.hireCost
                      ? accent
                      : const Color(0xFF252C3A),
                  foregroundColor:
                      _balance >= adv.hireCost ? Colors.black : Colors.white38,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _balance >= adv.hireCost
                    ? () => _trigger(adv, AdvisorActionType.hire)
                    : null,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 14),
                label: Text(
                  '${en ? "Hire Advisor" : "Kadroya Al"} • ${MoneyFormatter.formatTl(adv.hireCost)}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
